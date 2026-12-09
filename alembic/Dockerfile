FROM banking-app:local

WORKDIR /code

COPY alembic.ini .
COPY alembic ./alembic

CMD ["alembic", "upgrade", "head"]