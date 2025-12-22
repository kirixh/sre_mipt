#!/bin/sh
set -euo pipefail

SQL_FILE="/migrations/init.sql"
DB_NAME="${PGDATABASE:-}"

if [ ! -f "${SQL_FILE}" ]; then
  echo "no migration file found, skipping"
  exit 0
fi

if [ -z "${DB_NAME}" ]; then
  echo "PGDATABASE is not set, aborting"
  exit 1
fi

echo "checking if database ${DB_NAME} exists"
if ! PGPASSWORD="${PGPASSWORD:-}" PGDATABASE=postgres psql -tAc "SELECT 1 FROM pg_database WHERE datname='${DB_NAME}'" | grep -qx 1; then
  echo "creating database ${DB_NAME}"
  PGPASSWORD="${PGPASSWORD:-}" PGDATABASE=postgres psql -v ON_ERROR_STOP=1 -c "CREATE DATABASE \"${DB_NAME}\";"
else
  echo "database ${DB_NAME} already exists"
fi

echo "running migrations with advisory lock"
PGPASSWORD="${PGPASSWORD:-}" psql -v ON_ERROR_STOP=1 <<'SQL'
SELECT pg_advisory_lock(42);
\set applied 0
SELECT count(*) > 0 AS applied FROM information_schema.tables WHERE table_schema='public' AND table_name='cities';
\gset
\if :applied
  \echo 'migration already applied, skipping'
  SELECT pg_advisory_unlock(42);
  \q
\endif
\echo 'lock acquired, running migration'
\i /migrations/init.sql
SELECT pg_advisory_unlock(42);
SQL
echo "migration done"
