#!/bin/sh
# IceStore start script for Gogs.
#   - Hands /data (made by ZimaOS as root) to the image's git user.
#   - On the first start, writes /data/gogs/conf/app.ini with this install's
#     own SECRET_KEY, SQLite, and the built-in SSH server on 2222 (published
#     as SSH_PORT). INSTALL_LOCK stays off, so Gogs still shows its install
#     page, filled in with these values, where people make the admin.
#   - An existing app.ini is never touched again: people change settings
#     there (Files app: AppData/gogs/data/gogs/conf/app.ini).
set -eu

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

CONF=/data/gogs/conf/app.ini
mkdir -p /data/gogs/conf /data/gogs/data /data/gogs/log /data/git /data/ssh

if [ ! -s "$CONF" ]; then
  key=$(openssl rand -hex 32)
  [ -n "$key" ] || { log "could not make a secret key"; exit 1; }
  (umask 077; cat > "$CONF.tmp" <<INI
BRAND_NAME = Gogs
RUN_USER   = git
RUN_MODE   = prod

[server]
EXTERNAL_URL     = ${PUBLIC_URL:-http://localhost:7024}/
DOMAIN           = localhost
HTTP_PORT        = 3000
START_SSH_SERVER = true
SSH_PORT         = ${SSH_PORT:-7025}
SSH_LISTEN_PORT  = 2222

[database]
TYPE = sqlite3
PATH = /data/gogs/data/gogs.db

[repository]
ROOT = /data/git/gogs-repositories

[log]
ROOT_PATH = /data/gogs/log

[security]
INSTALL_LOCK = false
SECRET_KEY   = $key
INI
  ) && mv "$CONF.tmp" "$CONF"
  log "first start: wrote $CONF with a new SECRET_KEY; open the web page to finish the install"
fi

# git owns everything Gogs writes; only chown when it isn't already, so
# big repository folders aren't walked on every start.
[ "$(stat -c %u /data/gogs/conf)" = 1000 ] || chown -R git:git /data
chown git:git /data /data/gogs /data/git /data/ssh "$CONF"
chown git "/proc/$$/fd/1" "/proc/$$/fd/2" || true

cd /app/gogs
exec su-exec git:git "$@"
