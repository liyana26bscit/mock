from datetime import datetime, timedelta, timezone
import hashlib
import secrets

from pwdlib import PasswordHash
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import AuthSession, User

password_hasher = PasswordHash.recommended()
SESSION_TTL = timedelta(hours=12)
RESET_TOKEN_TTL = timedelta(minutes=30)
_bearer_scheme = HTTPBearer(auto_error=False)
_dummy_password_hash = password_hasher.hash(secrets.token_urlsafe(32))


def new_secret_token() -> str:
    return secrets.token_urlsafe(32)


def hash_token(token: str) -> str:
    return hashlib.sha256(token.encode("utf-8")).hexdigest()


def verify_password(password: str, encoded_hash: str | None) -> bool:
    if encoded_hash is None:
        password_hasher.verify(password, _dummy_password_hash)
        return False
    return password_hasher.verify(password, encoded_hash)


def get_active_auth_session(
    credentials: HTTPAuthorizationCredentials | None = Depends(_bearer_scheme),
    session: Session = Depends(get_db),
) -> AuthSession:
    unauthorized = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Authentication is required.",
        headers={"WWW-Authenticate": "Bearer"},
    )
    if credentials is None or credentials.scheme.lower() != "bearer":
        raise unauthorized

    auth_session = session.scalar(
        select(AuthSession).where(
            AuthSession.token_hash == hash_token(credentials.credentials)
        )
    )
    if (
        auth_session is None
        or auth_session.revoked_at is not None
        or is_expired(auth_session.expires_at)
    ):
        raise unauthorized
    return auth_session


def get_current_user(
    auth_session: AuthSession = Depends(get_active_auth_session),
    session: Session = Depends(get_db),
) -> User:
    user = session.get(User, auth_session.user_id)
    if user is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Authentication is required.",
            headers={"WWW-Authenticate": "Bearer"},
        )
    return user


def is_expired(expires_at: datetime) -> bool:
    if expires_at.tzinfo is None:
        expires_at = expires_at.replace(tzinfo=timezone.utc)
    return expires_at <= datetime.now(timezone.utc)
