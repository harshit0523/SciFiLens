import base64 # Encodes token fields into URL-safe text for the signed session token.
import hashlib # Provides PBKDF2 password hashing; the original password is not stored.
import hmac # Creates and securely compares signatures for session tokens.
import json # Converts API payloads and token claims between Python values and JSON.
import os # Reads deployment settings and secret values from environment variables.
import re # Validates and normalizes email addresses.
import secrets # Generates cryptographically random password salts and identifiers.
import sqlite3 # SQLite driver used for local development when PostgreSQL is not configured.
import time # Reads token timestamps and checks expiration.
import uuid # Generates unique user and record IDs.
from contextlib import asynccontextmanager # Defines FastAPI startup/shutdown setup for opening and preparing the database.
from datetime import datetime, timezone # Creates consistent UTC timestamps for records and tokens.
from pathlib import Path # Builds safe filesystem paths to database schema files.
from typing import Annotated, Any # Adds Python type information used by FastAPI and database adapters.

from fastapi import Depends, FastAPI, HTTPException, Query, status # FastAPI server, routes, request dependencies, errors, and response codes.
from fastapi.middleware.cors import CORSMiddleware # Controls which browser websites may call the API.
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer # Reads bearer session tokens from the Authorization request header.
from google.auth.exceptions import GoogleAuthError # Handles errors while checking Google identity tokens.
from google.auth.transport.requests import Request as GoogleRequest # Makes secure requests to Google while validating sign-in tokens.
from google.oauth2 import id_token as google_id_token # Verifies that a Google ID token is genuine and intended for this app.
from pydantic import BaseModel, ConfigDict, Field # Validates and documents the data shapes accepted by API endpoints.

try:
    import psycopg
    from psycopg.rows import dict_row
except ImportError:  # PostgreSQL support is optional for local SQLite development.
    psycopg = None
    dict_row = None

DATABASE_INTEGRITY_ERRORS = (sqlite3.IntegrityError,) + (
    (psycopg.IntegrityError,) if psycopg is not None else ()
)

ROOT = Path(__file__).resolve().parents[1]
DATABASE_PATH = Path(
    os.environ.get("SCIFILENS_DATABASE_PATH", str(ROOT / "data" / "scifilens.sqlite3"))
)
DATABASE_URL = os.environ.get("SCIFILENS_DATABASE_URL", "").strip()
SCHEMA_PATH = ROOT / "schema.sql"
POSTGRES_SCHEMA_PATH = ROOT / "schema_postgres.sql"
PASSWORD_ROUNDS = 310_000
TOKEN_LIFETIME_SECONDS = 60 * 60 * 24
bearer = HTTPBearer(auto_error=False)


def utc_now() -> str:
    return datetime.now(timezone.utc).isoformat()


# Adapter that lets endpoint code use the same SQL interface for SQLite and PostgreSQL.
class DatabaseConnection:
    """Small adapter that keeps endpoint SQL portable between SQLite and PostgreSQL."""

    def __init__(self, connection: Any, *, postgres: bool):
        self._connection = connection
        self._postgres = postgres

    def execute(self, query: str, parameters: tuple[Any, ...] = ()) -> Any:
        if self._postgres:
            query = query.replace("?", "%s")
        return self._connection.execute(query, parameters)

    def commit(self) -> None:
        self._connection.commit()

    def close(self) -> None:
        self._connection.close()


# Chooses Neon/PostgreSQL in deployment, or local SQLite for development.
def connect_database() -> DatabaseConnection:
    if DATABASE_URL:
        if psycopg is None:
            raise RuntimeError("Install backend requirements to use PostgreSQL.")
        url = DATABASE_URL
        if url.startswith("postgres://"):
            url = "postgresql://" + url[len("postgres://") :]
        connection = psycopg.connect(url, row_factory=dict_row)
        return DatabaseConnection(connection, postgres=True)

    DATABASE_PATH.parent.mkdir(parents=True, exist_ok=True)
    connection = sqlite3.connect(DATABASE_PATH, timeout=10)
    connection.row_factory = sqlite3.Row
    connection.execute("PRAGMA foreign_keys = ON")
    connection.execute("PRAGMA journal_mode = WAL")
    return DatabaseConnection(connection, postgres=False)


@asynccontextmanager
# Runs once at API startup to validate settings and create database tables if needed.
async def lifespan(_: FastAPI):
    requires_postgres = os.environ.get("SCIFILENS_REQUIRE_POSTGRES", "").lower() == "true"
    if requires_postgres and not DATABASE_URL:
        raise RuntimeError("SCIFILENS_DATABASE_URL is required for this deployment.")
    connection = connect_database()
    try:
        if DATABASE_URL:
            statements = POSTGRES_SCHEMA_PATH.read_text(encoding="utf-8").split(";")
            for statement in statements:
                if statement.strip():
                    connection.execute(statement)
            connection.commit()
        else:
            connection._connection.executescript(SCHEMA_PATH.read_text(encoding="utf-8"))
    finally:
        connection.close()
    yield


app = FastAPI(
    title="SciFiLens API",
    description="Independent account and learning-progress API for SciFiLens.",
    version="1.0.0",
    lifespan=lifespan,
)

allowed_origins = [
    origin.strip()
    for origin in os.environ.get("SCIFILENS_CORS_ORIGINS", "").split(",")
    if origin.strip()
]
if allowed_origins:
    app.add_middleware(
        CORSMiddleware,
        allow_origins=allowed_origins,
        allow_credentials=True,
        allow_methods=["GET", "POST", "PUT", "DELETE"],
        allow_headers=["Authorization", "Content-Type"],
    )


# Opens a database connection for a request and guarantees it is closed afterward.
def get_db():
    connection = connect_database()
    try:
        yield connection
    finally:
        connection.close()


Database = Annotated[DatabaseConnection, Depends(get_db)]


class RegisterRequest(BaseModel):
    model_config = ConfigDict(populate_by_name=True)
    display_name: str = Field(alias="displayName", min_length=1, max_length=60)
    email: str = Field(min_length=3, max_length=254)
    password: str = Field(min_length=8, max_length=128)


class LoginRequest(BaseModel):
    email: str = Field(min_length=3, max_length=254)
    password: str = Field(min_length=1, max_length=128)


class GoogleLoginRequest(BaseModel):
    id_token: str = Field(alias="idToken", min_length=20, max_length=8192)
    model_config = ConfigDict(populate_by_name=True)


class ProfileUpdate(BaseModel):
    model_config = ConfigDict(populate_by_name=True)
    display_name: str = Field(alias="displayName", min_length=1, max_length=60)


class LikeRequest(BaseModel):
    model_config = ConfigDict(populate_by_name=True)
    concept_id: str = Field(alias="conceptId", min_length=1, max_length=120)


class SavedMovieRequest(BaseModel):
    model_config = ConfigDict(populate_by_name=True)
    movie_id: str = Field(alias="movieId", min_length=1, max_length=120)


class QuizAttemptRequest(BaseModel):
    category: str = Field(min_length=1, max_length=80)
    score: int = Field(ge=0)
    total: int = Field(gt=0, le=500)


def _secret_key() -> bytes:
    value = os.environ.get("SCIFILENS_SECRET_KEY", "")
    if len(value) < 32:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Set SCIFILENS_SECRET_KEY to a random value of at least 32 characters.",
        )
    return value.encode("utf-8")


def _b64(value: bytes) -> str:
    return base64.urlsafe_b64encode(value).rstrip(b"=").decode("ascii")


# Creates a signed, expiring bearer token for an authenticated account.
def _issue_token(user_id: str) -> str:
    payload = _b64(
        json.dumps(
            {"sub": user_id, "exp": int(time.time()) + TOKEN_LIFETIME_SECONDS},
            separators=(",", ":"),
        ).encode("utf-8")
    )
    signature = _b64(
        hmac.new(_secret_key(), payload.encode("ascii"), hashlib.sha256).digest()
    )
    return f"{payload}.{signature}"


# Verifies a token signature and expiry, then returns its account ID.
def _decode_token(token: str) -> str:
    try:
        payload, signature = token.split(".", 1)
        expected = _b64(
            hmac.new(_secret_key(), payload.encode("ascii"), hashlib.sha256).digest()
        )
        if not hmac.compare_digest(signature, expected):
            raise ValueError("Invalid signature")
        padded = payload + "=" * (-len(payload) % 4)
        data = json.loads(base64.urlsafe_b64decode(padded.encode("ascii")))
        if not isinstance(data.get("sub"), str) or data.get("exp", 0) <= time.time():
            raise ValueError("Expired token")
        return data["sub"]
    except (ValueError, KeyError, TypeError, json.JSONDecodeError) as error:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired access token.",
            headers={"WWW-Authenticate": "Bearer"},
        ) from error


# FastAPI dependency: protects private routes by requiring a valid bearer token.
def current_user(
    credentials: Annotated[
        HTTPAuthorizationCredentials | None, Depends(bearer)
    ],
    db: Database,
) -> Any:
    if credentials is None or credentials.scheme.lower() != "bearer":
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Sign in to access this resource.",
            headers={"WWW-Authenticate": "Bearer"},
        )
    user_id = _decode_token(credentials.credentials)
    user = db.execute(
        "SELECT id, email, display_name, created_at FROM users WHERE id = ?",
        (user_id,),
    ).fetchone()
    if user is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Account no longer exists.",
            headers={"WWW-Authenticate": "Bearer"},
        )
    return user


CurrentUser = Annotated[Any, Depends(current_user)]


def _user_json(user: Any) -> dict[str, str]:
    return {
        "id": user["id"],
        "email": user["email"],
        "displayName": user["display_name"],
        "createdAt": user["created_at"],
    }


# Derives a salted PBKDF2-HMAC-SHA256 hash instead of saving a raw password.
def _hash_password(password: str, salt: bytes | None = None) -> str:
    actual_salt = salt or secrets.token_bytes(16)
    digest = hashlib.pbkdf2_hmac(
        "sha256", password.encode("utf-8"), actual_salt, PASSWORD_ROUNDS
    )
    return f"{_b64(actual_salt)}${_b64(digest)}"


# Checks a submitted password against its stored hash using constant-time comparison.
def _verify_password(password: str, encoded: str) -> bool:
    try:
        salt_text, expected = encoded.split("$", 1)
        salt = base64.urlsafe_b64decode(salt_text + "=" * (-len(salt_text) % 4))
        actual = _hash_password(password, salt).split("$", 1)[1]
        return hmac.compare_digest(actual, expected)
    except (ValueError, TypeError):
        return False


def _validated_email(email: str) -> str:
    normalized = email.strip().lower()
    if not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", normalized):
        raise HTTPException(status_code=422, detail="Enter a valid email address.")
    return normalized


def _session_response(user: Any) -> dict[str, object]:
    return {"accessToken": _issue_token(user["id"]), "user": _user_json(user)}


# Public health check used to confirm the deployed API is responding.
@app.get("/v1/health")
def health() -> dict[str, str]:
    return {"status": "ok", "service": "SciFiLens API"}


# Creates an account and returns a login session after validating the request.
@app.post("/v1/auth/register", status_code=status.HTTP_201_CREATED)
def register(body: RegisterRequest, db: Database) -> dict[str, object]:
    _secret_key()
    email = _validated_email(body.email)
    user_id = str(uuid.uuid4())
    try:
        db.execute(
            """INSERT INTO users (id, email, display_name, password_hash, created_at)
               VALUES (?, ?, ?, ?, ?)""",
            (
                user_id,
                email,
                body.display_name.strip(),
                _hash_password(body.password),
                utc_now(),
            ),
        )
        db.commit()
    except DATABASE_INTEGRITY_ERRORS as error:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="An account with this email already exists.",
        ) from error
    user = db.execute(
        "SELECT id, email, display_name, created_at FROM users WHERE id = ?",
        (user_id,),
    ).fetchone()
    return _session_response(user)


# Checks email/password credentials and returns a login session.
@app.post("/v1/auth/login")
def login(body: LoginRequest, db: Database) -> dict[str, object]:
    _secret_key()
    email = _validated_email(body.email)
    user = db.execute("SELECT * FROM users WHERE email = ?", (email,)).fetchone()
    if user is None or not _verify_password(body.password, user["password_hash"]):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Email or password is incorrect.",
            headers={"WWW-Authenticate": "Bearer"},
        )
    return _session_response(user)


# Verifies a Google ID token on the server before signing the user into SciFiLens.
@app.post("/v1/auth/google")
def login_with_google(body: GoogleLoginRequest, db: Database) -> dict[str, object]:
    client_id = os.environ.get("SCIFILENS_GOOGLE_CLIENT_ID", "").strip()
    if not client_id:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Google sign-in is not configured on the SciFiLens account server.",
        )
    try:
        claims = google_id_token.verify_oauth2_token(
            body.id_token, GoogleRequest(), audience=client_id
        )
    except (ValueError, GoogleAuthError) as error:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Google sign-in could not verify this account. Please try again.",
        ) from error

    email = _validated_email(str(claims.get("email", "")))
    if claims.get("email_verified") is not True:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Verify your Google email address before signing in.",
        )
    subject = str(claims.get("sub", "")).strip()
    if not subject:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Google did not provide a valid account identifier.",
        )

    user = db.execute(
        """SELECT users.* FROM oauth_identities
           JOIN users ON users.id = oauth_identities.user_id
           WHERE provider = 'google' AND subject = ?""",
        (subject,),
    ).fetchone()
    if user is None:
        user = db.execute("SELECT * FROM users WHERE email = ?", (email,)).fetchone()
        if user is None:
            user_id = str(uuid.uuid4())
            display_name = str(claims.get("name", "")).strip()[:60]
            if not display_name:
                display_name = email.split("@", 1)[0][:60] or "Explorer"
            db.execute(
                """INSERT INTO users
                   (id, email, display_name, password_hash, created_at)
                   VALUES (?, ?, ?, ?, ?)""",
                (
                    user_id,
                    email,
                    display_name,
                    _hash_password(secrets.token_urlsafe(48)),
                    utc_now(),
                ),
            )
            user = db.execute("SELECT * FROM users WHERE id = ?", (user_id,)).fetchone()
        db.execute(
            """INSERT INTO oauth_identities (provider, subject, user_id, created_at)
               VALUES ('google', ?, ?, ?)""",
            (subject, user["id"], utc_now()),
        )
        db.commit()
    return _session_response(user)


# The following protected routes read or update the signed-in user profile/progress.
@app.get("/v1/profile")
def get_profile(db: Database, user: CurrentUser) -> dict[str, object]:
    likes = db.execute(
        "SELECT concept_id FROM concept_likes WHERE user_id = ? ORDER BY created_at DESC",
        (user["id"],),
    ).fetchall()
    movies = db.execute(
        "SELECT movie_id FROM saved_movies WHERE user_id = ? ORDER BY created_at DESC",
        (user["id"],),
    ).fetchall()
    counts = db.execute(
        "SELECT COUNT(*) AS count FROM quiz_attempts WHERE user_id = ?",
        (user["id"],),
    ).fetchone()
    return {
        "user": _user_json(user),
        "likedConceptIds": [row["concept_id"] for row in likes],
        "savedMovieIds": [row["movie_id"] for row in movies],
        "quizCount": counts["count"],
    }


@app.put("/v1/profile")
def update_profile(
    body: ProfileUpdate, db: Database, user: CurrentUser
) -> dict[str, object]:
    name = body.display_name.strip()
    if not name:
        raise HTTPException(status_code=422, detail="Display name cannot be blank.")
    db.execute("UPDATE users SET display_name = ? WHERE id = ?", (name, user["id"]))
    db.commit()
    updated = db.execute(
        "SELECT id, email, display_name, created_at FROM users WHERE id = ?",
        (user["id"],),
    ).fetchone()
    return {"user": _user_json(updated)}


@app.get("/v1/profile/likes")
def list_likes(db: Database, user: CurrentUser) -> dict[str, list[str]]:
    rows = db.execute(
        "SELECT concept_id FROM concept_likes WHERE user_id = ? ORDER BY created_at DESC",
        (user["id"],),
    ).fetchall()
    return {"conceptIds": [row["concept_id"] for row in rows]}


@app.post("/v1/profile/likes")
def add_like(body: LikeRequest, db: Database, user: CurrentUser) -> dict[str, bool]:
    db.execute(
        """INSERT INTO concept_likes (user_id, concept_id, created_at)
           VALUES (?, ?, ?) ON CONFLICT (user_id, concept_id) DO NOTHING""",
        (user["id"], body.concept_id, utc_now()),
    )
    db.commit()
    return {"saved": True}


@app.delete("/v1/profile/likes/{concept_id}")
def remove_like(concept_id: str, db: Database, user: CurrentUser) -> dict[str, bool]:
    db.execute(
        "DELETE FROM concept_likes WHERE user_id = ? AND concept_id = ?",
        (user["id"], concept_id),
    )
    db.commit()
    return {"saved": False}


@app.get("/v1/profile/saved-movies")
def list_saved_movies(db: Database, user: CurrentUser) -> dict[str, list[str]]:
    rows = db.execute(
        "SELECT movie_id FROM saved_movies WHERE user_id = ? ORDER BY created_at DESC",
        (user["id"],),
    ).fetchall()
    return {"movieIds": [row["movie_id"] for row in rows]}


@app.post("/v1/profile/saved-movies")
def add_saved_movie(
    body: SavedMovieRequest, db: Database, user: CurrentUser
) -> dict[str, bool]:
    db.execute(
        """INSERT INTO saved_movies (user_id, movie_id, created_at)
           VALUES (?, ?, ?) ON CONFLICT (user_id, movie_id) DO NOTHING""",
        (user["id"], body.movie_id, utc_now()),
    )
    db.commit()
    return {"saved": True}


@app.delete("/v1/profile/saved-movies/{movie_id}")
def remove_saved_movie(movie_id: str, db: Database, user: CurrentUser) -> dict[str, bool]:
    db.execute(
        "DELETE FROM saved_movies WHERE user_id = ? AND movie_id = ?",
        (user["id"], movie_id),
    )
    db.commit()
    return {"saved": False}


@app.get("/v1/quiz-attempts")
def list_quiz_attempts(
    db: Database,
    user: CurrentUser,
    limit: int = Query(default=50, ge=1, le=100),
) -> dict[str, list[dict[str, object]]]:
    rows = db.execute(
        """SELECT id, category, score, total, completed_at
           FROM quiz_attempts WHERE user_id = ?
           ORDER BY completed_at DESC LIMIT ?""",
        (user["id"], limit),
    ).fetchall()
    return {
        "attempts": [
            {
                "id": row["id"],
                "category": row["category"],
                "score": row["score"],
                "total": row["total"],
                "completedAt": row["completed_at"],
            }
            for row in rows
        ]
    }


@app.post("/v1/quiz-attempts", status_code=status.HTTP_201_CREATED)
def save_quiz_attempt(
    body: QuizAttemptRequest, db: Database, user: CurrentUser
) -> dict[str, object]:
    if body.score > body.total:
        raise HTTPException(status_code=422, detail="Score cannot exceed total questions.")
    attempt_id = str(uuid.uuid4())
    completed_at = utc_now()
    db.execute(
        """INSERT INTO quiz_attempts
           (id, user_id, category, score, total, completed_at)
           VALUES (?, ?, ?, ?, ?, ?)""",
        (attempt_id, user["id"], body.category.strip(), body.score, body.total, completed_at),
    )
    db.commit()
    return {
        "id": attempt_id,
        "category": body.category.strip(),
        "score": body.score,
        "total": body.total,
        "completedAt": completed_at,
    }
