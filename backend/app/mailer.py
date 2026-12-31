from dataclasses import dataclass
from email.message import EmailMessage
import os
import smtplib
import ssl
from urllib.parse import urlencode, urlsplit, urlunsplit


@dataclass(frozen=True)
class SMTPSettings:
    host: str
    port: int
    username: str
    password: str
    sender: str
    reset_url: str
    use_ssl: bool

    @classmethod
    def from_environment(cls) -> "SMTPSettings":
        required = {
            "host": os.getenv("RESOLVEA_SMTP_HOST"),
            "username": os.getenv("RESOLVEA_SMTP_USERNAME"),
            "password": os.getenv("RESOLVEA_SMTP_PASSWORD"),
            "sender": os.getenv("RESOLVEA_SMTP_FROM"),
        }
        missing = [name for name, value in required.items() if not value]
        if missing:
            raise ValueError("SMTP settings are incomplete.")

        try:
            port = int(os.getenv("RESOLVEA_SMTP_PORT", "587"))
        except ValueError as error:
            raise ValueError("RESOLVEA_SMTP_PORT must be a number.") from error
        if not 1 <= port <= 65535:
            raise ValueError("RESOLVEA_SMTP_PORT is outside the valid range.")

        use_ssl_value = os.getenv("RESOLVEA_SMTP_USE_SSL", "false").lower()
        if use_ssl_value not in {"true", "false"}:
            raise ValueError("RESOLVEA_SMTP_USE_SSL must be true or false.")

        reset_url = os.getenv(
            "RESOLVEA_PASSWORD_RESET_URL",
            "http://localhost:8080/",
        )
        parsed_url = urlsplit(reset_url)
        if parsed_url.scheme not in {"http", "https"} or not parsed_url.netloc:
            raise ValueError(
                "RESOLVEA_PASSWORD_RESET_URL must be an absolute HTTP URL."
            )

        return cls(
            host=required["host"] or "",
            port=port,
            username=required["username"] or "",
            password=required["password"] or "",
            sender=required["sender"] or "",
            reset_url=reset_url,
            use_ssl=use_ssl_value == "true",
        )


def build_password_reset_url(base_url: str, token: str) -> str:
    parts = urlsplit(base_url)
    reset_fragment = f"/?{urlencode({'reset_token': token})}"
    return urlunsplit(
        (
            parts.scheme,
            parts.netloc,
            parts.path,
            parts.query,
            reset_fragment,
        )
    )


def send_password_reset_email(
    settings: SMTPSettings,
    email: str,
    token: str,
) -> None:
    message = EmailMessage()
    message["Subject"] = "Reset your RESOLVEA password"
    message["From"] = settings.sender
    message["To"] = email
    reset_url = build_password_reset_url(settings.reset_url, token)
    message.set_content(
        "A password reset was requested for your RESOLVEA account.\n\n"
        "Use this link within 30 minutes to choose a new password:\n"
        f"{reset_url}\n\n"
        "If you did not request a reset, you can ignore this email."
    )

    context = ssl.create_default_context()
    if settings.use_ssl:
        with smtplib.SMTP_SSL(
            settings.host,
            settings.port,
            timeout=10,
            context=context,
        ) as server:
            server.login(settings.username, settings.password)
            server.send_message(message)
        return

    with smtplib.SMTP(settings.host, settings.port, timeout=10) as server:
        server.ehlo()
        server.starttls(context=context)
        server.ehlo()
        server.login(settings.username, settings.password)
        server.send_message(message)
