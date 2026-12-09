"""allow registered in user_accountactivity activity check

Revision ID: 9e7d3b255e97
Revises: 3e8fc76400cc
Create Date: 2026-12-01 14:42:26.667310

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa
# SQLModel maps a bare `str` field to sqlmodel.sql.sqltypes.AutoString, and
# autogenerate renders that fully-qualified name into the migration body.
# Without this import every generated revision dies with NameError: name
# 'sqlmodel' is not defined. Unused in revisions that touch no str column,
# which is harmless.
import sqlmodel


# revision identifiers, used by Alembic.
revision: str = '9e7d3b255e97'
down_revision: Union[str, Sequence[str], None] = '3e8fc76400cc'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


# The bare token, not the full "ck_user_accountactivity_account_activity_valid":
# Alembic feeds it through the naming convention, as in 195721f396f8. Same
# string schemas.py hands enum_check().
CONSTRAINT = "account_activity_valid"
TABLE = "user_accountactivity"


def upgrade() -> None:
    """Upgrade schema."""
    # UserAccountActivity gained REGISTERED, which register_user logs, but the
    # live constraint still only allowed login and logout. Every registration
    # failed with a CheckViolation after the user, account and holder rows had
    # already been committed, so the client got a 500 for a user that existed.
    # Alembic doesn't diff CHECK constraints, so this is written by hand.
    op.drop_constraint(CONSTRAINT, TABLE, type_="check")
    op.create_check_constraint(
        CONSTRAINT,
        TABLE,
        "activity IN ('login', 'logout', 'registered')",
    )


def downgrade() -> None:
    """Downgrade schema."""
    # The old constraint can't be added back while 'registered' rows exist,
    # because Postgres checks existing rows when a constraint is created.
    op.execute(f"DELETE FROM {TABLE} WHERE activity = 'registered'")
    op.drop_constraint(CONSTRAINT, TABLE, type_="check")
    op.create_check_constraint(
        CONSTRAINT,
        TABLE,
        "activity IN ('login', 'logout')",
    )
