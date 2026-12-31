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
flutter run -d chrome --web-port=8080
```

Run frontend checks with `flutter analyze` and `flutter test` from `frontend/`.
The registration form connects to `http://127.0.0.1:8000` by default. For an
Android emulator, use
`flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000`.

## Backend

```powershell
cd backend
py -m venv .venv
.\.venv\Scripts\Activate.ps1
py -m pip install -e ".[dev]"
uvicorn app.main:app --reload
```

The health endpoint is available at `http://127.0.0.1:8000/health`, registration
at `http://127.0.0.1:8000/api/auth/register`, and interactive API documentation
at `http://127.0.0.1:8000/docs`. SQLite data is stored in
`backend/resolvea.db` by default and is ignored by Git.
For Android emulator testing, run the API with `--host 0.0.0.0` and use the
`10.0.2.2` API base URL shown above.

Login, logout, and one-time password recovery are available under `/api/auth`.
Password recovery requires SMTP environment settings; see [backend/README.md](backend/README.md).
Categories, the calculator, history, and guide require a login. Sessions remain
in memory only, expire after 12 hours, and are revoked when the user logs out or
resets their password.

After login, the Dashboard greets the signed-in user and displays sample
grievance statistics, activity, and navigation actions. Grievance actions are a
local-only prototype: they do not submit cases to an agency, and sample records
are cleared when the session ends. Tracking accepts demo reference numbers and
shows each sample record's current status, submission date, and progress
updates. The Categories page provides searchable
Education, Banking, Electricity, Transport, and Consumer grievance topics; topic
cards open a preliminary eligibility self-check with tailored questions and
required/optional document-preparation checklists and progress. Checklist
requirements are not agency filing rules; the self-check is not an official
decision. A four-stage preparation guide shows progress through preparation,
external submission, and follow-up; it does not file or track a real case.
Continuing opens the local-only sample form with the chosen category preselected.
The complaint form validates category, subject, description, and department;
submissions remain in the current demo session and are not sent to an agency.
PDF/JPG/PNG attachments are size/type checked and previewed locally; file
contents are not uploaded or persisted.

Run backend tests from `backend/` with `pytest`.

## Git

This project uses the existing Git repository on the `main` branch. Review changes with
`git status`; stage only intended project files. Do not commit credentials, local environment
files, generated build output, or runtime logs.
