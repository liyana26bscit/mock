from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import User
from app.schemas import RegistrationRequest, RegistrationResponse
from app.security import password_hasher

router = APIRouter(tags=["registration"])


@router.post(
    "/auth/register",
    response_model=RegistrationResponse,
    status_code=status.HTTP_201_CREATED,
)
def register_user(
    registration: RegistrationRequest,
    session: Session = Depends(get_db),
) -> RegistrationResponse:
    existing_user = session.scalar(
        select(User.id).where(User.email == registration.email)
    )
    if existing_user is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="An account with this email already exists.",
        )

    user = User(
        name=registration.name,
        email=registration.email,
        phone=registration.phone,
        address=registration.address,
        password_hash=password_hasher.hash(registration.password),
    )
    session.add(user)

    try:
        session.commit()
    except IntegrityError as error:
        session.rollback()
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="An account with this email already exists.",
        ) from error

    session.refresh(user)
    return RegistrationResponse(id=user.id, name=user.name, email=user.email)
