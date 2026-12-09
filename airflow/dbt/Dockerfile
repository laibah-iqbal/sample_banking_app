# dbt v2, for running the project as a batch job in Compose. The project itself
# is bind-mounted at /dbt by docker-compose.yml, which also sets the entrypoint
# (run_and_publish.sh, from that mount), so this image holds only the tool.
# dbt downloads its own DuckDB driver on first use, so no separate driver install.
FROM python:3.12-slim

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

WORKDIR /dbt
