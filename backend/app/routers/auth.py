from datetime import datetime, timezone
import logging
from smtplib import SMTPException

from fastapi import APIRouter, BackgroundTasks, Depends, HTTPException, Response
from sqlalchemy import select, update
from sqlalchemy.orm import Session

from app.database import get_db
from app.mailer import SMTPSettings, send_password_reset_email
from app.models import AuthSession, PasswordResetToken, User
from app.schemas import (
    AuthMessageResponse,
    ForgotPasswordRequest,
    LoginRequest,
    LoginResponse,
    RegistrationResponse,
    ResetPasswordRequest,
)
from app.security import (
    RESET_TOKEN_TTL,
    SESSION_TTL,
    get_active_auth_session,
    get_current_user,
    hash_token,
    is_expired,
    new_secret_token,
    password_hasher,
    verify_password,
)

logger = logging.getLogger(__name__)
router = APIRouter(prefix="/auth", tags=["authentication"])


@router.post("/login", response_model=LoginResponse)
def login(
    credentials: LoginRequest,
    response: Response,
    session: Session = Depends(get_db),
) -> LoginResponse:
    user = session.scalar(select(User).where(User.email == credentials.email))
    if not verify_password(
        credentials.password,
        user.password_hash if user is not None else None,
    ):
        raise HTTPException(
            status_code=401,
            detail="Email or password is incorrect.",
            headers={"WWW-Authenticate": "Bearer"},
        )

    token = new_secret_token()
    expires_at = datetime.now(timezone.utc) + SESSION_TTL
    auth_session = AuthSession(
        user_id=user.id,
        token_hash=hash_token(token),
        expires_at=expires_at,
    )
    session.add(auth_session)
    session.commit()

    response.headers["Cache-Control"] = "no-store"
    return LoginResponse(
        access_token=token,
        expires_at=expires_at,
        user=RegistrationResponse(id=user.id, name=user.name, email=user.email),
    )


@router.get("/me", response_model=RegistrationResponse)
def get_me(
    response: Response,
    user: User = Depends(get_current_user),
) -> RegistrationResponse:
    response.headers["Cache-Control"] = "no-store"
    return RegistrationResponse(id=user.id, name=user.name, email=user.email)


@router.post("/logout", status_code=204)
def logout(
    auth_session: AuthSession = Depends(get_active_auth_session),
    session: Session = Depends(get_db),
) -> Response:
    auth_session.revoked_at = datetime.now(timezone.utc)
    session.commit()
    return Response(status_code=204)


@router.post(
    "/forgot-password",
    response_model=AuthMessageResponse,
    status_code=202,
)
def forgot_password(
    request: ForgotPasswordRequest,
    background_tasks: BackgroundTasks,
    session: Session = Depends(get_db),
) -> AuthMessageResponse:
    try:
        smtp_settings = SMTPSettings.from_environment()
    except ValueError as error:
        raise HTTPException(
            status_code=503,
            detail="Password recovery email is not configured.",
        ) from error

    user = session.scalar(select(User).where(User.email == request.email))
    if user is not None:
        now = datetime.now(timezone.utc)
        session.execute(
            update(PasswordResetToken)
            .where(
                PasswordResetToken.user_id == user.id,
                PasswordResetToken.used_at.is_(None),
            )
            .values(used_at=now)
        )
        token = new_secret_token()
        session.add(
            PasswordResetToken(
                user_id=user.id,
                token_hash=hash_token(token),
                expires_at=now + RESET_TOKEN_TTL,
            )
        )
        session.commit()
        background_tasks.add_task(
            _deliver_password_reset_email,
            smtp_settings,
            user.email,
            token,
        )

    return AuthMessageResponse(
        message=(
            "If an account matches that email, "
            "reset instructions will be sent."
        )
    )


def _deliver_password_reset_email(
    settings: SMTPSettings,
    email: str,
    token: str,
) -> None:
    try:
        send_password_reset_email(settings, email, token)
    except (OSError, ValueError, SMTPException):
        logger.exception("Password-reset email delivery failed.")


@router.post("/reset-password", status_code=204)
def reset_password(
    request: ResetPasswordRequest,
    session: Session = Depends(get_db),
) -> Response:
    reset_token = session.scalar(
        select(PasswordResetToken).where(
            PasswordResetToken.token_hash == hash_token(request.token)
        )
    )
    if (
        reset_token is None
        or reset_token.used_at is not None
        or is_expired(reset_token.expires_at)
    ):
        raise HTTPException(
            status_code=400,
            detail="Reset link is invalid or expired.",
        )

    now = datetime.now(timezone.utc)
    result = session.execute(
        update(PasswordResetToken)
        .where(
            PasswordResetToken.id == reset_token.id,
            PasswordResetToken.used_at.is_(None),
        )
        .values(used_at=now)
    )
    if result.rowcount != 1:
        session.rollback()
        raise HTTPException(
            status_code=400,
            detail="Reset link is invalid or expired.",
        )

    user = session.get(User, reset_token.user_id)
    if user is None:
        session.rollback()
        raise HTTPException(
            status_code=400,
            detail="Reset link is invalid or expired.",
        )

    user.password_hash = password_hasher.hash(request.password)
    session.execute(
        update(AuthSession)
        .where(
            AuthSession.user_id == user.id,
            AuthSession.revoked_at.is_(None),
        )
        .values(revoked_at=now)
    )
    session.execute(
        update(PasswordResetToken)
        .where(
            PasswordResetToken.user_id == user.id,
            PasswordResetToken.id != reset_token.id,
            PasswordResetToken.used_at.is_(None),
        )
        .values(used_at=now)
    )
    session.commit()
    return Response(status_code=204)
