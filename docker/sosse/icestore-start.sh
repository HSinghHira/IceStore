#!/bin/bash
# IceStore start script for SOSSE: hands over to upstream's own start
# (/pg_run.sh: PostgreSQL, migrations, nginx, uWSGI and the crawlers).
# The first admin is made later by icestore-admin, from upstream's
# /run.sh, once the database is ready.
set -eu

if [ "${AIO_DRY_RUN:-}" = "1" ]; then
  grep -q '^/usr/local/bin/icestore-admin$' /run.sh
  echo "[icestore] dry run: start scripts in place"
  exit 0
fi

exec "$@"
