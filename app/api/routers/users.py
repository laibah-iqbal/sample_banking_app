from faker import Faker
from fastapi import APIRouter, Depends, status
from sqlmodel import select

from app.api.routers import data_models
from app.api.routers.authentication import hash_password
from app.api.utils.oauth2 import get_current_user
from app.core.database import schemas
from app.core.database.session import SessionDep
from app.core.utils.transaction_helpers import log_account_activity

router = APIRouter(prefix="/users", tags=["users"])
fake = Faker()

@router.post("", response_model=data_models.UserOut, status_code=status.HTTP_201_CREATED)
async def register_user(payload: data_models.UserBase, session: SessionDep) -> schemas.User:
    password_hash = hash_password(payload.password)
    user = schemas.User(
        email=payload.email,
        password_hash=password_hash,
        phone_number=payload.phone_number,
        first_name=payload.first_name,
        last_name=payload.last_name,
        date_of_birth=payload.date_of_birth,
        address=payload.address,
    )
    user_id = user.id
    session.add(user)
    session.commit()
    session.refresh(user)
    
    account = schemas.Account(
        balance=0,
        status="active",
        account_type=fake.random_element(elements=("checking", "savings")),
        iban=fake.unique.iban(),
    )
    account_id = account.id
    session.add(account)
    session.commit()
    session.refresh(account)
    
    accountholder = schemas.AccountHolder(
        user_id=user_id,
        account_id=account_id,
        relationship="primary"
    )
    session.add(accountholder)
    session.commit()
    session.refresh(accountholder)
    
    log_account_activity(activity="registered", activity_outcome="success",
                         session=session, user_id=user_id)
    
    return user

@router.get("/accounts", response_model=list[data_models.AccountBase])
async def get_user_accounts(session: SessionDep, current_user: data_models.UserBase = Depends(get_current_user)):
    return current_user.accounts

@router.post("/account_history/{account_id}", response_model=list[data_models.LedgerEntry])
async def select_account(account_id: str, session: SessionDep, current_user: data_models.UserBase = Depends(get_current_user)):
    ledger_entries = session.exec(
            select(schemas.LedgerEntry, schemas.Transaction.destination_account_iban, schemas.Transaction.txn_type)
            .join(schemas.Transaction, schemas.LedgerEntry.transaction_id == schemas.Transaction.id)
            .where(schemas.LedgerEntry.account_id == account_id)
        ).all()
    # implement pagination and filtering by date range
    return ledger_entries

