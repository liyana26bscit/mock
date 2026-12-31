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

For Flutter Web on port 8080, the API's default CORS configuration allows
`localhost:8080` and `127.0.0.1:8080`. Set `RESOLVEA_ALLOWED_ORIGINS` to a
comma-separated list of trusted frontend origins when deploying.

For local Android-emulator development only, make the API reachable from the emulator:

```powershell
uvicorn app.main:app --reload --host 0.0.0.0
```

Run backend tests from this directory with `pytest`. Use HTTPS and a production
database configuration when deploying outside local development.
