import asyncio
from datetime import datetime, timezone
from decimal import Decimal
import json
from typing import NamedTuple
import uuid

from sqlmodel import Session, select, update


from app.api.routers import data_models
from app.core.database import session, schemas
from app.api.utils import oauth2

from app.core.database.schemas import (
    AccountType,
    Direction,
    Account
)

class InsufficientFunds(Exception):
    """Raised when a debit would take an account below zero."""


def _internal_account_id(session: Session) -> uuid.UUID:
    """
    Resolve the internal clearing account. Only the id is read here — the
    balance is left until _lock_accounts so it is never read outside a lock.
    .one() means a missing or ambiguous internal account fails loudly rather
    than silently booking against whichever one happens to be picked.
    """
    return session.exec(
        select(Account.id).where(Account.account_type == AccountType.INTERNAL)
    ).one()


def _lock_accounts(
    session: Session, *account_ids: uuid.UUID
) -> dict[uuid.UUID, Account]:
    """
    Row-lock every account a transaction touches, returned keyed by id.

    Two things matter here. The lock has to be taken before the balance is
    read, or two concurrent writers both compute from the same stale value
    and one update is silently lost. And the locks must be acquired in a
    consistent order across all operations — otherwise two opposing
    transfers (A->B and B->A) each hold one row, wait on the other, and
    deadlock.
    """
    ordered = sorted({uuid.UUID(str(account_id)) for account_id in account_ids})
    return {
        account_id: session.exec(
            select(Account).where(Account.id == account_id).with_for_update()
        ).one()
        for account_id in ordered
    }


def _apply_entry(
    session: Session,
    account: Account,
    direction: Direction,
    amount: Decimal,
    transaction_id: uuid.UUID,
) -> schemas.LedgerEntry:
    """
    Move `amount` on an already-locked account and record the matching entry.
    balance_after is derived from the same locked read that produces the new
    balance, so the ledger cannot drift from accounts.balance.
    """
    if direction is Direction.DEBIT:
        new_balance = account.balance - amount
    else:
        new_balance = account.balance + amount

    account.balance = new_balance

    entry = schemas.LedgerEntry(
        transaction_id=transaction_id,
        account_iban=account.iban,
        direction=direction,
        amount=amount,
        balance_after=new_balance,
    )
    session.add(entry)
    return entry


def _account_id_by_iban(session: Session, iban: str) -> uuid.UUID | None:
    """
    Resolve an IBAN to an account id, or None if this system doesn't hold that
    account. Only the id is read, so the balance is still only ever read under
    lock in _lock_accounts.
    """
    return session.exec(
        select(Account.id).where(Account.iban == iban)
    ).one_or_none()


def _record_untracked_entry(
    session: Session,
    iban: str,
    direction: Direction,
    amount: Decimal,
    transaction_id: uuid.UUID,
) -> schemas.LedgerEntry:
    """
    Record an entry against an account this system doesn't hold — an external
    IBAN, say. There's no row to lock and no balance to maintain, so
    balance_after stays NULL; the entry exists so the transaction still
    satisfies debits == credits.
    """
    entry = schemas.LedgerEntry(
        transaction_id=transaction_id,
        account_iban=iban,
        direction=direction,
        amount=amount,
        balance_after=None,
    )
    session.add(entry)
    return entry


def _require_funds(account: Account, amount: Decimal) -> None:
    if account.balance < amount:
        raise InsufficientFunds(
            f"Account {account.iban} holds {account.balance}, needs {amount}"
        )


def process_deposit(
    *,
    session: Session,
    account_id: uuid.UUID,
    amount: Decimal,
    transaction_id: uuid.UUID,
) -> list[schemas.LedgerEntry]:
    """
    Money entering the system: customer credited, internal clearing account
    debited. Does not commit — the caller commits once so the entries, the
    balances and the transaction status all land in one database transaction.
    """
    internal_id = _internal_account_id(session)
    accounts = _lock_accounts(session, internal_id, account_id)

    return [
        _apply_entry(
            session, accounts[internal_id], Direction.DEBIT, amount, transaction_id
        ),
        _apply_entry(
            session,
            accounts[uuid.UUID(str(account_id))],
            Direction.CREDIT,
            amount,
            transaction_id,
        ),
    ]


def process_withdrawal(
    *,
    session: Session,
    account_id: uuid.UUID,
    amount: Decimal,
    transaction_id: uuid.UUID,
) -> list[schemas.LedgerEntry]:
    """Money leaving the system: customer debited, clearing account credited."""
    internal_id = _internal_account_id(session)
    accounts = _lock_accounts(session, internal_id, account_id)
    customer = accounts[uuid.UUID(str(account_id))]

    _require_funds(customer, amount)

    return [
        _apply_entry(session, customer, Direction.DEBIT, amount, transaction_id),
        _apply_entry(
            session, accounts[internal_id], Direction.CREDIT, amount, transaction_id
        ),
    ]


def process_transfer(
    *,
    session: Session,
    source_account_id: uuid.UUID,
    target_account_iban: str,
    amount: Decimal,
    transaction_id: uuid.UUID,
) -> list[schemas.LedgerEntry]:
    """
    Money moving out of the source account to `target_account_iban`.

    The target is addressed by IBAN rather than id because it need not be an
    account this system holds. If it is, it gets locked and its balance
    maintained like any other. If it isn't, the credit is still recorded
    against the raw IBAN with a NULL balance_after — so the transaction
    balances either way, and we never write a one-sided entry.
    """
    target_id = _account_id_by_iban(session, target_account_iban)

    to_lock = [source_account_id] if target_id is None else [source_account_id, target_id]
    accounts = _lock_accounts(session, *to_lock)

    source = accounts[uuid.UUID(str(source_account_id))]
    _require_funds(source, amount)

    debit = _apply_entry(session, source, Direction.DEBIT, amount, transaction_id)

    if target_id is None:
        credit = _record_untracked_entry(
            session, target_account_iban, Direction.CREDIT, amount, transaction_id
        )
    else:
        credit = _apply_entry(
            session, accounts[target_id], Direction.CREDIT, amount, transaction_id
        )

    return [debit, credit]