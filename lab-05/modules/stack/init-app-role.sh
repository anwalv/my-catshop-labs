#!/bin/sh
set -eu
psql -v ON_ERROR_STOP=1 -U postgres -d catshop -v pw="$APP_DB_PASSWORD" <<'SQL'
CREATE ROLE catshop LOGIN PASSWORD :'pw';
GRANT USAGE, CREATE ON SCHEMA public TO catshop;
SQL
