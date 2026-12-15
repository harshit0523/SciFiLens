-- SQLite schema used locally when a PostgreSQL database URL is not configured.
-- SQLite setting that enforces references between related tables.
PRAGMA foreign_keys = ON;

-- Accounts: unique email, display name, password hash, and creation time.
CREATE TABLE IF NOT EXISTS users (
    id TEXT PRIMARY KEY,
    email TEXT NOT NULL UNIQUE COLLATE NOCASE,
    display_name TEXT NOT NULL,
    password_hash TEXT NOT NULL,
    created_at TEXT NOT NULL
);

-- Maps verified Google or other provider identities to SciFiLens users.
CREATE TABLE IF NOT EXISTS oauth_identities (
    provider TEXT NOT NULL,
    subject TEXT NOT NULL,
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at TEXT NOT NULL,
    PRIMARY KEY (provider, subject),
    UNIQUE (provider, user_id)
);

-- Stores liked science concept IDs per account.
CREATE TABLE IF NOT EXISTS concept_likes (
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    concept_id TEXT NOT NULL,
    created_at TEXT NOT NULL,
    PRIMARY KEY (user_id, concept_id)
);

-- Stores saved movie IDs per account.
CREATE TABLE IF NOT EXISTS saved_movies (
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    movie_id TEXT NOT NULL,
    created_at TEXT NOT NULL,
    PRIMARY KEY (user_id, movie_id)
);

-- Stores quiz category, score, total questions, and completion time.
CREATE TABLE IF NOT EXISTS quiz_attempts (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    category TEXT NOT NULL,
    score INTEGER NOT NULL CHECK (score >= 0),
    total INTEGER NOT NULL CHECK (total > 0 AND score <= total),
    completed_at TEXT NOT NULL
);

-- Makes each users newest quiz results faster to retrieve.
CREATE INDEX IF NOT EXISTS quiz_attempts_user_date
    ON quiz_attempts(user_id, completed_at DESC);
