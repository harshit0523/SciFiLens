# SciFiLens

SciFiLens is an independent Flutter learning app about the science behind science fiction. It does not embed, import, or call the SciFiLens reference website. Learning content ships with the app and is available offline.

## What is implemented

- Material 3 dark theme, responsive mobile layouts, and five-section bottom navigation.
- Searchable, category-filtered movie and science libraries with detailed explanations.
- Movie science plausibility notes, saved films, and liked concepts.
- WHAT IF thought experiments with explicit assumptions and step-by-step consequences.
- Interactive gravity, orbit, wave, circuit, and constant-speed models.
- 15 film-linked physics simulations with adjustable controls and animated canvas views, bundled for offline use.
- Safe, instructional at-home experiments.
- Timed quizzes with topic/difficulty selection, immediate feedback, explanations, and local score history.
- Guest browsing and local progress without an account.
- Email/password registration and login, Google sign-in, and an independent SQLite REST backend for profiles, likes, saved films, and quiz attempts.
- A profile photo picker that saves an optimized image on the device.

The poster-like artwork is generated with gradients and Material icons, so the initial app does not download third-party images or depend on external image hosts.

## Project layout

```text
lib/
  core/theme/             Material 3 palette and component theme
  data/                   Offline movie, science, WHAT IF, experiment, and quiz content
  features/               Home, movies, science, discovery, quizzes, and profile screens
  models/                 Typed learning-content models
  services/               Local progress, authentication, REST client, cloud sync
  widgets/                Reusable cards, detail sheets, headings, and empty states
  app.dart                Primary navigation shell
  main.dart               Flutter entry point
assets/
  physics_at_the_movies.html  Offline canvas simulations adapted for the mobile app
backend/
  app/main.py             Independent FastAPI authentication and progress API
  schema.sql              SQLite user/profile/progress schema
  requirements.txt        Python backend dependencies
android/                  Android Gradle project configuration
test/                     Flutter widget and content-model tests
```

## Build prerequisites

Use Flutter 3.50.1 or newer with its bundled Dart SDK, JDK 17, and the Android SDK packages required by the project. Android Studio is not required; Flutter and the Android command-line tools are sufficient. Configure `ANDROID_HOME` or `ANDROID_SDK_ROOT` and accept SDK licenses with `flutter doctor --android-licenses`.

The Android Gradle project is already included, so do not run `flutter create` over the project. From the project root:

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
flutter build apk --release
```

The development environment used for this project has Flutter 3.50.1, Dart 3.14.0, JDK 17, and Android SDK command-line tools configured. Dart analysis, all Flutter widget/content tests, the backend HTTP integration test, and a debug APK build have passed. On this Windows machine, the release build is blocked because Application Control prevents Flutter's AOT compiler (`gen_snapshot`) and font-subsetting tool from running. Do not weaken that security policy; run the documented release command on a machine where those Flutter tools are permitted. Account access tokens currently live only in app memory, so a user signs in again after restarting the app. For Play Store distribution, configure a private Android signing key outside source control instead of the current debug signing configuration.

If a cloud-synced workspace locks generated build files, set `SCIFILENS_BUILD_DIR` to a relative path from `android/` and set Flutter's `build-dir` config to the matching path relative to the project root. Both paths must point to the same directory; unset these overrides to use the standard `build/` folder.

## Independent backend

The backend uses SQLite for a lightweight, self-hostable starting point. It stores password hashes (PBKDF2-HMAC-SHA256), signed expiring access tokens, profile names, liked concept IDs, saved movie IDs, and quiz results. The app does not require the backend for guest use. The API is intentionally separate from the reference site.

In PowerShell, from the project root:

```powershell
py -m venv backend\.venv
backend\.venv\Scripts\Activate.ps1
python -m pip install -r backend\requirements.txt
$env:SCIFILENS_SECRET_KEY = (python -c "import secrets; print(secrets.token_urlsafe(48))")
python -m uvicorn backend.app.main:app --host 0.0.0.0 --port 8000
```

For Google sign-in, create a Google Cloud OAuth project with an Android client for package `com.scifilens.app` and this app's signing SHA-1, plus a Web application OAuth client. Set `SCIFILENS_GOOGLE_CLIENT_ID` on the account API to the Web client ID, and build the app with both values:

```powershell
$env:SCIFILENS_GOOGLE_CLIENT_ID = "your-web-client-id.apps.googleusercontent.com"
flutter build apk --debug `
  --dart-define=API_BASE_URL=https://your-api.example `
  --dart-define=GOOGLE_SERVER_CLIENT_ID=your-web-client-id.apps.googleusercontent.com
```

The backend verifies Google ID tokens with Google's published keys and only accepts verified email addresses. The first Google login creates an account; a verified Google identity with an existing matching email is linked to that account. The app needs the deployed HTTPS API URL and OAuth client configuration before account sign-in can work.

### Free account API deployment

The repository includes a Render Blueprint in `render.yaml` for the free web-service plan and an optional Neon Postgres database. Render's free service may sleep after 15 minutes without requests, so the first sign-in after inactivity can take longer. Its local filesystem is temporary; the backend uses Neon Postgres when `SCIFILENS_DATABASE_URL` is set. Local development still uses SQLite when that variable is unset.

Neon's current free plan includes up to 1 GB of Postgres storage, 100 compute hours, and 5 GB of public data transfer per project. The database can scale to zero when idle and wake on the next query. The plan is free within these limits; if a provider offers an upgrade, stay on Free and do not enter payment details. See [Neon free plan limits](https://neon.com/docs/introduction/free-tier) and [Render free service limits](https://render.com/docs/free).

To set it up:

1. Create a Neon project on its Free plan. Choose a nearby region if offered, create the database, then use **Connect** and turn on connection pooling. Copy the PostgreSQL connection string; treat it like a password and do not put it in source code or send it in chat.
2. Push the SciFiLens source, including `render.yaml`, to the GitHub repository.
3. In Render choose **New → Blueprint**, select that repository and branch, and review that the service plan says **Free**.
4. When prompted, provide the Neon connection string for `SCIFILENS_DATABASE_URL` and the Google **Web application** client ID for `SCIFILENS_GOOGLE_CLIENT_ID`. Do not use the Android client ID or any client secret.
5. Render generates `SCIFILENS_SECRET_KEY`. Keep the service on Free; do not upgrade or enter payment details.
6. After deployment, open `https://<service-name>.onrender.com/v1/health`; it should return `{"status":"ok","service":"SciFiLens API"}`.
7. Rebuild and install the Android app with the deployed URL and Web client ID as `API_BASE_URL` and `GOOGLE_SERVER_CLIENT_ID`. The APK already on a phone won't learn the new API URL automatically.

Google OAuth is currently in Testing mode. Each Google account that needs to sign in must be added under **Google Auth Platform → Audience → Test users**; adding one tester does not let them authorize other accounts. Keep the app in Testing while you test; publishing is a separate step and may require completing Google's branding and verification requirements.

Optional configuration:

- `SCIFILENS_DATABASE_PATH`: SQLite file location (defaults to `backend/data/scifilens.sqlite3`).
- `SCIFILENS_CORS_ORIGINS`: comma-separated allowed browser origins; no browser origins are allowed unless configured. Native Android requests do not use browser CORS.
- `SCIFILENS_SECRET_KEY`: required random secret of at least 32 characters. Keep it private and stable; never commit it.

The API uses bearer access tokens. For local Android emulator development, the API host is commonly reachable at `http://10.0.2.2:8000`; a physical phone needs a reachable host on the same network. Debug builds permit cleartext traffic for local development only; release builds require HTTPS. The app can ask for the account API URL on the Profile screen and save it on that device. A build-time `API_BASE_URL` is used unless the user has saved a device-specific URL:

```powershell
flutter run --dart-define=API_BASE_URL=https://your-api.example
```

Supported routes:

| Method | Route | Purpose |
|---|---|---|
| GET | `/v1/health` | Health check |
| POST | `/v1/auth/register` | Create account and return a bearer token |
| POST | `/v1/auth/login` | Sign in and return a bearer token |
| POST | `/v1/auth/google` | Verify a Google ID token and return a bearer token |
| GET / PUT | `/v1/profile` | Read profile/progress IDs or update display name |
| GET / POST | `/v1/profile/likes` | List or like concept IDs |
| DELETE | `/v1/profile/likes/{concept_id}` | Unlike a concept |
| GET / POST | `/v1/profile/saved-movies` | List or save movie IDs |
| DELETE | `/v1/profile/saved-movies/{movie_id}` | Remove a saved movie |
| GET / POST | `/v1/quiz-attempts` | Read or store quiz scores |

Interactive API documentation is available at `/docs` while the backend is running. SQLite content and quiz questions remain bundled in the app; only user-specific progress is sent to the configured backend. Quiz results, likes, and saved movies are stored locally first and synced when an authenticated session exists. If cloud sync fails, the app reports the error and the on-device copy remains available.

Run the backend HTTP integration test with:

```powershell
py -m unittest backend.tests.test_api
```

## Dependencies

Flutter/Dart package dependencies are declared in `pubspec.yaml`:

- `material_ui`: Flutter Material UI compatibility on current Flutter SDKs.
- `http`: REST API calls.
- `shared_preferences`: small on-device sets and quiz history.
- `webview_flutter`: runs the bundled, offline canvas simulation page inside the Simulators section.
- `flutter_test` and `flutter_lints`: tests and analysis.

The backend dependencies are in `backend/requirements.txt`:

- `fastapi`: typed REST endpoints and request validation.
- `uvicorn[standard]`: ASGI development server.

No third-party database, authentication provider, hosted content API, or existing website credentials are required.
