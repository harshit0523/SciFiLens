import json
import os
import shutil
import socket
import subprocess
import sys
import tempfile
import time
import unittest
import urllib.error
import urllib.request
import uuid
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parents[2]


class ApiIntegrationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp_path = Path(tempfile.mkdtemp(prefix="scifilens-api-test-"))
        cls.database_path = cls.temp_path / "test.sqlite3"
        with socket.socket() as listener:
            listener.bind(("127.0.0.1", 0))
            cls.port = listener.getsockname()[1]
        cls.base_url = f"http://127.0.0.1:{cls.port}"
        environment = os.environ.copy()
        environment["SCIFILENS_SECRET_KEY"] = "test-only-secret-" + ("x" * 40)
        environment["SCIFILENS_DATABASE_PATH"] = str(cls.database_path)
        cls.server = subprocess.Popen(
            [
                sys.executable,
                "-m",
                "uvicorn",
                "backend.app.main:app",
                "--host",
                "127.0.0.1",
                "--port",
                str(cls.port),
            ],
            cwd=PROJECT_ROOT,
            env=environment,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
        deadline = time.monotonic() + 15
        while time.monotonic() < deadline:
            if cls.server.poll() is not None:
                raise RuntimeError("SciFiLens API test server exited during startup.")
            try:
                cls.request("/v1/health")
                return
            except (urllib.error.URLError, TimeoutError):
                time.sleep(0.1)
        raise TimeoutError("SciFiLens API test server did not start.")

    @classmethod
    def tearDownClass(cls):
        if hasattr(cls, "server") and cls.server.poll() is None:
            cls.server.terminate()
            cls.server.wait(timeout=10)
        if hasattr(cls, "temp_path"):
            for attempt in range(10):
                try:
                    shutil.rmtree(cls.temp_path)
                    break
                except PermissionError:
                    if attempt == 9:
                        raise
                    time.sleep(0.2)

    @classmethod
    def request(cls, path, method="GET", body=None, token=None, expected=200):
        headers = {"Accept": "application/json"}
        data = None
        if body is not None:
            headers["Content-Type"] = "application/json"
            data = json.dumps(body).encode("utf-8")
        if token:
            headers["Authorization"] = f"Bearer {token}"
        request = urllib.request.Request(
            cls.base_url + path, data=data, headers=headers, method=method
        )
        try:
            response = urllib.request.urlopen(request, timeout=5)
            code, content = response.status, response.read()
        except urllib.error.HTTPError as error:
            code, content = error.code, error.read()
            error.close()
        if code != expected:
            raise AssertionError(
                f"{method} {path}: expected {expected}, received {code}: {content!r}"
            )
        return json.loads(content) if content else {}

    def test_account_and_learning_progress_round_trip(self):
        email = f"{uuid.uuid4().hex}@example.invalid"
        registration = self.request(
            "/v1/auth/register",
            "POST",
            {
                "displayName": "Test Explorer",
                "email": email,
                "password": "test-password-123",
            },
            expected=201,
        )
        token = registration["accessToken"]
        self.assertEqual(registration["user"]["displayName"], "Test Explorer")
        self.request("/v1/profile", expected=401)

        login = self.request(
            "/v1/auth/login",
            "POST",
            {"email": email, "password": "test-password-123"},
        )
        self.assertEqual(login["user"]["id"], registration["user"]["id"])

        self.request(
            "/v1/profile/likes", "POST", {"conceptId": "gravity"}, token
        )
        self.request(
            "/v1/profile/likes", "POST", {"conceptId": "gravity"}, token
        )
        self.request(
            "/v1/profile/saved-movies",
            "POST",
            {"movieId": "interstellar"},
            token,
        )
        attempt = self.request(
            "/v1/quiz-attempts",
            "POST",
            {"category": "Physics", "score": 2, "total": 3},
            token,
            expected=201,
        )
        profile = self.request("/v1/profile", token=token)
        self.assertEqual(profile["likedConceptIds"], ["gravity"])
        self.assertEqual(profile["savedMovieIds"], ["interstellar"])
        self.assertEqual(profile["quizCount"], 1)

        attempts = self.request("/v1/quiz-attempts", token=token)["attempts"]
        self.assertEqual(len(attempts), 1)
        self.assertEqual(attempts[0]["id"], attempt["id"])
        self.request(
            "/v1/profile",
            "PUT",
            {"displayName": "Updated Explorer"},
            token,
        )
        self.assertEqual(
            self.request("/v1/profile", token=token)["user"]["displayName"],
            "Updated Explorer",
        )
        self.request(
            "/v1/quiz-attempts",
            "POST",
            {"category": "Physics", "score": 4, "total": 3},
            token,
            expected=422,
        )
        self.request("/v1/profile/likes/gravity", "DELETE", token=token)
        self.assertEqual(
            self.request("/v1/profile", token=token)["likedConceptIds"],
            [],
        )


if __name__ == "__main__":
    unittest.main()
