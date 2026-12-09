import os

import duckdb
import streamlit as st

# In Docker this is the published copy on the shared `warehouse` volume
# (docker-compose.yml sets it). Run on the host, it falls back to the file dbt
# writes next to the project.
DUCKDB_PATH = os.environ.get("DUCKDB_PATH", "../dbt/warehouse.duckdb")


@st.cache_data(ttl=600)
def query(sql: str, params: list | None = None):
    """Run a read-only query against the warehouse and return a DataFrame.

    Opens a short-lived connection per query and caches the result, not the
    connection. DuckDB lets one process write a file or many read it, never
    both, so a connection held open for the app's lifetime would make the next
    `dbt run` fail with "Could not set lock on file".

    Query gold (or silver) tables only. The staging models are views that read
    MinIO, and this app has no MinIO credentials.
    """
    if not os.path.exists(DUCKDB_PATH):
        raise FileNotFoundError(
            f"{DUCKDB_PATH} doesn't exist yet. Build it with `docker compose run --rm dbt`."
        )
    with duckdb.connect(DUCKDB_PATH, read_only=True) as con:
        return con.execute(sql, params or []).df()

def _get_transactions_data():
    """Get the transactions data from the warehouse."""
    sql = """
        select created_date as date,
        count(*) as number_of_transactions,
        count(case when failure_reason = 'Fraudulent transaction.' then 1 end) as number_of_fraudulent_transactions
        from main_gold.fct_transactions
        where year(created_date) = year(current_date)
        group by created_date
        order by created_date desc
    """
    return query(sql)