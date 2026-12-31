# RESOLVEA

RESOLVEA is a Flutter frontend paired with a Python FastAPI backend. The existing Flutter
screens are retained as the starting point; product-specific features can be added as requirements
are defined.

GitHub repository: [liyana26bscit/mock](https://github.com/liyana26bscit/mock).

## Project structure

```text
.
├── backend/       # FastAPI service and backend dependencies
├── frontend/      # Flutter application
├── assets/        # Documentation images and screenshots
├── apk/           # Release APK output
└── setup/         # Existing project setup resources
```

## Prerequisites

- Flutter SDK (stable)
- Python 3.11+
- Git

## Frontend

```powershell
cd frontend
flutter pub get
flutter run
```

Run frontend checks with `flutter analyze` and `flutter test` from `frontend/`.

## Backend

```powershell
cd backend
py -m venv .venv
.\.venv\Scripts\Activate.ps1
py -m pip install -e ".[dev]"
uvicorn app.main:app --reload
```

The health endpoint is available at `http://127.0.0.1:8000/health`. Interactive API
documentation is available at `http://127.0.0.1:8000/docs`.

Run backend tests from `backend/` with `pytest`.

## Git

This project uses the existing Git repository on the `main` branch. Review changes with
`git status`; stage only intended project files. Do not commit credentials, local environment
files, generated build output, or runtime logs.
