from datetime import datetime, timedelta, timezone
from urllib.parse import parse_qs, urlsplit

from fastapi.testclient import TestClient
from sqlalchemy import select

from app.mailer import build_password_reset_url
from app.models import AuthSession

REGISTRATION_DATA = {
    "name": "Jordan Reyes",
    "email": "jordan@example.com",
    "phone": "+1 (202) 555-0142",
    "address": "12 Example Street, Springfield",
    "password": "Rainwater-Password-8",
}


def register(client: TestClient) -> None:
    response = client.post("/api/auth/register", json=REGISTRATION_DATA)
    assert response.status_code == 201


def login(client: TestClient, password: str = "Rainwater-Password-8") -> str:
    response = client.post(
        "/api/auth/login",
        json={"email": "JORDAN@example.com", "password": password},
    )
    assert response.status_code == 200
    return response.json()["access_token"]


def test_login_rejects_bad_credentials_without_revealing_account(
    client: TestClient,
) -> None:
    register(client)
    existing_account = client.post(
        "/api/auth/login",
        json={"email": "jordan@example.com", "password": "wrong-password"},
    )
    missing_account = client.post(
        "/api/auth/login",
        json={"email": "nobody@example.com", "password": "wrong-password"},
    )

    assert existing_account.status_code == 401
    assert existing_account.json() == missing_account.json()


def test_logout_revokes_session_and_protected_me_requires_login(
    client: TestClient,
    test_session_factory,
) -> None:
    register(client)
    token = login(client)
    headers = {"Authorization": f"Bearer {token}"}

    current_user = client.get("/api/auth/me", headers=headers)
    logout_response = client.post("/api/auth/logout", headers=headers)
    revoked_user = client.get("/api/auth/me", headers=headers)
    anonymous_user = client.get("/api/auth/me")

    assert current_user.status_code == 200
    assert current_user.json()["email"] == "jordan@example.com"
    assert logout_response.status_code == 204
    assert revoked_user.status_code == 401
    assert anonymous_user.status_code == 401
    with test_session_factory() as session:
        stored_session = session.scalar(select(AuthSession))
    assert stored_session is not None
    assert stored_session.token_hash != token
    assert len(stored_session.token_hash) == 64


def test_expired_session_cannot_access_protected_me(
    client: TestClient,
    test_session_factory,
) -> None:
    register(client)
    token = login(client)
    with test_session_factory() as session:
        auth_session = session.scalar(select(AuthSession))
        assert auth_session is not None
        auth_session.expires_at = datetime.now(timezone.utc) - timedelta(
            seconds=1
        )
        session.commit()

    response = client.get(
        "/api/auth/me",
        headers={"Authorization": f"Bearer {token}"},
    )

    assert response.status_code == 401


def test_cors_preflight_allows_bearer_authorization_header(
    client: TestClient,
) -> None:
    response = client.options(
        "/api/auth/logout",
        headers={
            "Origin": "http://localhost:8080",
            "Access-Control-Request-Method": "POST",
            "Access-Control-Request-Headers": "authorization,content-type",
        },
    )

    assert response.status_code == 200
    assert "authorization" in response.headers[
        "access-control-allow-headers"
    ].lower()


def test_password_reset_is_single_use_and_revokes_sessions(
    client: TestClient,
    monkeypatch,
) -> None:
    delivered: list[tuple[str, str]] = []

    def capture_email(settings, email: str, token: str) -> None:
        delivered.append((email, token))

    monkeypatch.setenv("RESOLVEA_SMTP_HOST", "smtp.example.test")
    monkeypatch.setenv("RESOLVEA_SMTP_USERNAME", "mailer")
    monkeypatch.setenv("RESOLVEA_SMTP_PASSWORD", "test-secret")
    monkeypatch.setenv("RESOLVEA_SMTP_FROM", "noreply@example.test")
    monkeypatch.setattr(
        "app.routers.auth.send_password_reset_email",
        capture_email,
    )
    register(client)
    active_session = login(client)

    forgot_response = client.post(
        "/api/auth/forgot-password",
        json={"email": "jordan@example.com"},
    )
    assert forgot_response.status_code == 202
    assert forgot_response.json() == {
        "message": (
            "If an account matches that email, "
            "reset instructions will be sent."
        )
    }
    assert delivered and delivered[0][0] == "jordan@example.com"

    reset_token = delivered[0][1]
    reset_response = client.post(
        "/api/auth/reset-password",
        json={"token": reset_token, "password": "New-Rainwater-Password-9"},
    )
    reused_token = client.post(
        "/api/auth/reset-password",
        json={"token": reset_token, "password": "Another-Rainwater-Password"},
    )
    revoked_session = client.get(
        "/api/auth/me",
        headers={"Authorization": f"Bearer {active_session}"},
    )
    old_password = client.post(
        "/api/auth/login",
        json={
            "email": "jordan@example.com",
            "password": "Rainwater-Password-8",
        },
    )
    new_password = client.post(
        "/api/auth/login",
        json={
            "email": "jordan@example.com",
            "password": "New-Rainwater-Password-9",
        },
    )

    assert reset_response.status_code == 204
    assert reused_token.status_code == 400
    assert revoked_session.status_code == 401
    assert old_password.status_code == 401
    assert new_password.status_code == 200


def test_forgot_password_does_not_disclose_unknown_email(
    client: TestClient,
    monkeypatch,
) -> None:
    monkeypatch.setenv("RESOLVEA_SMTP_HOST", "smtp.example.test")
    monkeypatch.setenv("RESOLVEA_SMTP_USERNAME", "mailer")
    monkeypatch.setenv("RESOLVEA_SMTP_PASSWORD", "test-secret")
    monkeypatch.setenv("RESOLVEA_SMTP_FROM", "noreply@example.test")

    response = client.post(
        "/api/auth/forgot-password",
        json={"email": "nobody@example.com"},
    )

    assert response.status_code == 202
    assert response.json() == {
        "message": (
            "If an account matches that email, "
            "reset instructions will be sent."
        )
    }


def test_forgot_password_requires_smtp_configuration(
    client: TestClient,
    monkeypatch,
) -> None:
    for setting in (
        "RESOLVEA_SMTP_HOST",
        "RESOLVEA_SMTP_USERNAME",
        "RESOLVEA_SMTP_PASSWORD",
        "RESOLVEA_SMTP_FROM",
    ):
        monkeypatch.delenv(setting, raising=False)

    response = client.post(
        "/api/auth/forgot-password",
        json={"email": "nobody@example.com"},
    )

    assert response.status_code == 503


def test_password_reset_token_is_placed_in_url_fragment() -> None:
    reset_url = build_password_reset_url(
        "https://resolvea.example/reset",
        "opaque-reset-token",
    )
    fragment = urlsplit(reset_url).fragment

    assert urlsplit(reset_url).scheme == "https"
    assert fragment.startswith("/?")
    assert parse_qs(fragment.split("?", maxsplit=1)[1]) == {
        "reset_token": ["opaque-reset-token"],
    }
