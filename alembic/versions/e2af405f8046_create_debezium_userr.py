"""Create the debezium replication role

Revision ID: e2af405f8046
Revises: 07d9e6820274
"""
import os
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa
import sqlmodel

revision: str = 'e2af405f8046'
# Before 3e8fc76400cc, which grants SELECT to this role.
down_revision: Union[str, Sequence[str], None] = '07d9e6820274'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None

ROLE = "debezium"


def _role_exists(conn) -> bool:
    return conn.execute(
        sa.text("SELECT 1 FROM pg_roles WHERE rolname = :r"), {"r": ROLE}
    ).scalar() is not None


def upgrade() -> None:
    # [] not .get(): a missing password should fail, not become 'None'.
    password = os.environ["DEBEZIUM_PASSWORD"]
    conn = op.get_bind()
    # Postgres has no CREATE ROLE IF NOT EXISTS, and databases set up by the
    # old init script already have this role.
    if not _role_exists(conn):
        # Bound, so psycopg2 quotes the password; a ' in it can't break the SQL.
        conn.execute(
            sa.text(f"CREATE ROLE {ROLE} WITH REPLICATION LOGIN PASSWORD :pw"),
            {"pw": password},
        )


def downgrade() -> None:
    conn = op.get_bind()
    if _role_exists(conn):
        # DROP ROLE fails while any GRANT to it remains; DROP OWNED revokes them.
        op.execute(f"DROP OWNED BY {ROLE}")
        op.execute(f"DROP ROLE {ROLE}")