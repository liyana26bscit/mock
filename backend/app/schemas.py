from typing import Any

from pydantic import BaseModel, EmailStr, Field, field_validator


class RegistrationRequest(BaseModel):
    name: str = Field(min_length=2, max_length=100)
    email: EmailStr = Field(max_length=254)
    phone: str = Field(
        min_length=7,
        max_length=24,
        pattern=r"^\+?[0-9(). -]+$",
    )
    address: str = Field(min_length=5, max_length=250)
    password: str = Field(min_length=8, max_length=128)

    @field_validator("name", "address", mode="before")
    @classmethod
    def trim_text_fields(cls, value: Any) -> Any:
        return value.strip() if isinstance(value, str) else value

    @field_validator("email")
    @classmethod
    def normalize_email(cls, value: EmailStr) -> str:
        return str(value).lower()

    @field_validator("phone", mode="before")
    @classmethod
    def trim_phone(cls, value: Any) -> Any:
        return value.strip() if isinstance(value, str) else value

    @field_validator("phone")
    @classmethod
    def normalize_phone(cls, value: str) -> str:
        digits = "".join(
            character for character in value if character.isdigit()
        )
        if not 7 <= len(digits) <= 15:
            raise ValueError("Phone number must contain 7 to 15 digits.")
        return f"+{digits}" if value.startswith("+") else digits


class RegistrationResponse(BaseModel):
    id: int
    name: str
    email: EmailStr
