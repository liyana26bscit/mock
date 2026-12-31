import pytest
from fastapi.testclient import TestClient
from sqlalchemy import select

from app.models import User
from app.security import password_hasher

REGISTRATION_DATA = {
    "name": "Jordan Reyes",
    "email": "jordan@example.com",
    "phone": "+1 (202) 555-0142",
    "address": "12 Example Street, Springfield",
    "password": "Rainwater-Password-8",
}


def test_health_check(client: TestClient) -> None:
    response = client.get("/health")

    assert response.status_code == 200
    assert response.json() == {"status": "ok", "service": "resolvea-api"}


def test_registration_persists_user_and_hashes_password(
    client: TestClient,
    test_session_factory,
) -> None:
    response = client.post("/api/auth/register", json=REGISTRATION_DATA)

    assert response.status_code == 201
    assert response.json() == {
        "id": 1,
        "name": "Jordan Reyes",
        "email": "jordan@example.com",
    }

    with test_session_factory() as session:
        user = session.scalar(
            select(User).where(User.email == "jordan@example.com")
        )

    assert user is not None
    assert user.phone == "+12025550142"
    assert user.address == REGISTRATION_DATA["address"]
    assert user.password_hash != REGISTRATION_DATA["password"]
    assert password_hasher.verify(
        REGISTRATION_DATA["password"],
        user.password_hash,
    )
    assert "password" not in response.json()
    assert "password_hash" not in response.json()


def test_registration_rejects_duplicate_email(client: TestClient) -> None:
    first_response = client.post("/api/auth/register", json=REGISTRATION_DATA)
    duplicate_data = {**REGISTRATION_DATA, "email": "JORDAN@example.com"}

    response = client.post("/api/auth/register", json=duplicate_data)

    assert first_response.status_code == 201
    assert response.status_code == 409
    assert (
        response.json()["detail"]
        == "An account with this email already exists."
    )


@pytest.mark.parametrize(
    "invalid_field,invalid_value",
    [
        ("name", "J"),
        ("email", "not-an-email"),
        ("phone", "letters only"),
        ("address", "123"),
        ("password", "short"),
    ],
)
def test_registration_rejects_invalid_fields(
    client: TestClient,
    invalid_field: str,
    invalid_value: str,
) -> None:
    registration_data = {**REGISTRATION_DATA, invalid_field: invalid_value}

    response = client.post("/api/auth/register", json=registration_data)

    assert response.status_code == 422
