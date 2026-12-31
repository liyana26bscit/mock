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

`GET /health` is the initial service health check. Run its test with `pytest`.
