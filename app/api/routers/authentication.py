from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import OAuth2PasswordRequestForm
from passlib.context import CryptContext
from sqlmodel import select

from app.api.utils.oauth2 import create_access_token
from app.core.database.schemas import User
from app.core.database.session import SessionDep
from app.core.utils.redis_clients import sync_redis
from app.core.utils.transaction_helpers import log_account_activity
from kafka import failed_login_attempts


router = APIRouter(tags=["authentication"])

pwd_context = CryptContext(
    schemes=["pbkdf2_sha256", "bcrypt"],
    deprecated=["bcrypt"],
    pbkdf2_sha256__rounds=600_000,
)


def hash_password(password: str) -> str:
    """Hash a password using PBKDF2-SHA256."""
    return pwd_context.hash(password)


def verify(plain_password: str, hashed_password: str) -> bool:
    return pwd_context.verify(plain_password, hashed_password)

@router.post('/login', status_code=status.HTTP_200_OK)
def login(*, user_credentials: OAuth2PasswordRequestForm = Depends(), session: SessionDep): # * allows non-default session argument to follow default user_credentials argument
    user = session.exec(
        select(User).where(User.email == user_credentials.username)
    ).first()

    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password.",
        )
        
    if not verify(user_credentials.password, user.password_hash):
        log_account_activity(activity="login", activity_outcome="failed",
                             outcome_reason="Invalid password.", session=session,
                             user_id=user.id)
        # Feeds the fraud model's login_attempts_last_30min feature.
        failed_login_attempts.record_failed_login(sync_redis, str(user.id))

        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid password.",
        )

    log_account_activity(activity="login",
                         activity_outcome="success",
                        session=session,
                        user_id=user.id)
    access_token = create_access_token(data={"user_id": str(user.id)})
    return {"access_token": access_token, "token_type": "bearer"}