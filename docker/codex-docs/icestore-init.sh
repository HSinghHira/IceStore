#!/bin/bash
# IceStore start script for CodeX Docs. Runs once per start:
#
#   - /data/secrets.env: the admin password and the token secret, made on
#     the first start. AUTH_PASSWORD set by hand wins.
#   - pages (/data/db) and uploads (/data/uploads) live in /data, and
#     /data/docs-config.yaml (written once) holds the title and menu.
#   - the CREDENTIALS box in the log shows the admin password.
#
# Then upstream's own command runs.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/db" "$DATA/uploads"
# Your settings file (title, menu, start page, ...). The password, secret and
# paths below always win over it.
if [ ! -e "$DATA/docs-config.yaml" ]; then
  log "first start: writing $DATA/docs-config.yaml"
  cat > "$DATA/docs-config.yaml" <<'YAML'
# CodeX Docs settings: https://github.com/codex-team/codex.docs
# Restart the app after a change. The admin password is in secrets.env.
frontend:
  title: "CodeX Docs"
  description: "Docs made with CodeX Docs"
  startPage: ""
  menu: []
YAML
fi
umask 077
touch "$SECRETS"
ensure_secret ADMIN_PASSWORD 9
ensure_secret AUTH_SECRET 32
umask 022
[ -n "${AUTH_PASSWORD:-}" ] || AUTH_PASSWORD=$(secret ADMIN_PASSWORD)
[ -n "$AUTH_PASSWORD" ] || { log "could not make the admin password"; exit 1; }

# CodeX Docs reads APP_CONFIG_<path> over its built-in defaults.
export APP_CONFIG_host=0.0.0.0
export APP_CONFIG_auth_password="$AUTH_PASSWORD"
export APP_CONFIG_auth_secret="$(secret AUTH_SECRET)"
export APP_CONFIG_database_driver=local APP_CONFIG_database_local_path="$DATA/db"
export APP_CONFIG_uploads_driver=local APP_CONFIG_uploads_local_path="$DATA/uploads"
[ -z "${DOCS_TITLE:-}" ] || export APP_CONFIG_frontend_title="$DOCS_TITLE"
[ -z "${DOCS_DESCRIPTION:-}" ] || export APP_CONFIG_frontend_description="$DOCS_DESCRIPTION"
[ -z "${DOCS_START_PAGE:-}" ] || export APP_CONFIG_frontend_startPage="$DOCS_START_PAGE"

cred_reset
cred_add URL "http://<your ZimaOS IP>:7953/auth"
cred_add PASSWORD "$AUTH_PASSWORD"
cred_note "Anyone can read the pages. Sign in with this password to write and edit."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:3000/ &

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
cd /usr/src/app
exec docker-entrypoint.sh "$@" -c "$DATA/docs-config.yaml"
