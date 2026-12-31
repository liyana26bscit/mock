# RESOLVEA backend

FastAPI service for RESOLVEA. Runtime and development dependencies are defined in
`pyproject.toml`.

From this directory, create and activate a virtual environment and install the project:

```powershell
py -m venv .venv
.\.venv\Scripts\Activate.ps1
py -m pip install -e ".[dev]"
uvicorn app.main:app --reload
```

The SQLite database defaults to `backend/resolvea.db` and its `users` table is
created when the API starts. Set `RESOLVEA_DATABASE_URL` before starting the API
to select another SQLAlchemy database URL. The database file is ignored by Git.

The registration endpoint is `POST /api/auth/register`. It validates the submitted
details, rejects duplicate email addresses, and stores an Argon2 password hash rather
than the original password. The response contains only the user's id, name, and email.

Authentication uses `POST /api/auth/login` to issue a random bearer token. Only its
SHA-256 hash is stored in the database; sessions expire after 12 hours and
`POST /api/auth/logout` revokes the active session. `GET /api/auth/me` is a protected
example endpoint. Password-reset tokens are also stored as hashes, expire after 30
minutes, can be used once, and reset all active sessions.

Password recovery requires an SMTP server that supports STARTTLS (default port 587)
or implicit TLS. Configure these environment variables before starting the API:

```powershell
$env:RESOLVEA_SMTP_HOST = "smtp.example.com"
$env:RESOLVEA_SMTP_PORT = "587"
$env:RESOLVEA_SMTP_USERNAME = "your-smtp-username"
$env:RESOLVEA_SMTP_PASSWORD = "your-smtp-password"
$env:RESOLVEA_SMTP_FROM = "noreply@example.com"
$env:RESOLVEA_PASSWORD_RESET_URL = "http://localhost:8080/"
```

For an implicit-TLS SMTP server (commonly port 465), set
`RESOLVEA_SMTP_USE_SSL=true`. Set the reset URL to the deployed HTTPS frontend when
deploying. Password-reset requests always return a generic response to avoid
revealing whether an email belongs to an account. Delivery errors are logged without
logging the reset token.

For Flutter Web on port 8080, the API's default CORS configuration allows
`localhost:8080` and `127.0.0.1:8080`. Set `RESOLVEA_ALLOWED_ORIGINS` to a
comma-separated list of trusted frontend origins when deploying.

For local Android-emulator development only, make the API reachable from the emulator:

```powershell
uvicorn app.main:app --reload --host 0.0.0.0
```

Run backend tests from this directory with `pytest`. Use HTTPS, a production
database, and rate limiting on authentication endpoints when deploying outside
local development. Keep SMTP credentials in environment secrets, never source
control.
