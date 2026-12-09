#!/bin/sh
# Builds the warehouse, then publishes a copy for the readers (Streamlit, and
# later the chatbot).
#
# Readers only ever open SERVING_PATH, never the file dbt writes, so they can't
# hold a lock that makes `dbt build` fail. The copy goes to a temporary name and
# is then renamed into place, so a reader never sees a half-written file: anyone
# with the old copy open keeps reading it, and the next connection gets the new
# one. If the build fails, set -e stops here and readers keep the last good copy.
#
# Extra arguments go to dbt, for example:
#   docker compose run --rm dbt --vars '{run_date: 2026-11-26}'
set -eu

dbt build --profiles-dir . "$@"

cp "$DUCKDB_PATH" "$SERVING_PATH.tmp"
mv "$SERVING_PATH.tmp" "$SERVING_PATH"
echo "published $SERVING_PATH"
