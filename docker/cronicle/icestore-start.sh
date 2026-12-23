#!/bin/sh
# IceStore start script for Cronicle.
#   - secret_key: made once, kept in /data/secrets.env and passed as
#     CRONICLE_secret_key (Cronicle reads CRONICLE_* as config overrides).
#   - First start: runs Cronicle's setup, then replaces the default admin
#     (password admin) with a made password, kept in /data/.admin_password
#     and shown in the CREDENTIALS box while that file exists.
set -eu

DATA=/data
PWFILE=$DATA/.admin_password
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cd /opt/cronicle

mkdir -p "$DATA/data" "$DATA/logs"
touch "$SECRETS"; chmod 600 "$SECRETS"
ensure_secret SECRET_KEY 24
export CRONICLE_secret_key="$(secret SECRET_KEY)"

if [ ! -d "$DATA/data/users" ]; then
  log "first start: setting Cronicle up"
  rm -f logs/cronicled.pid
  bin/control.sh setup >/dev/null
  pass=$(openssl rand -hex 12)
  node bin/storage-cli.js admin admin "$pass" >/dev/null
  (umask 077; printf '%s\n' "$pass" > "$PWFILE")
  log "first start: admin password made"
fi

if [ "${AIO_DRY_RUN:-}" = "1" ]; then
  echo "[icestore] dry run: setup, admin and secret ready, stopping"
  exit 0
fi

if [ -s "$PWFILE" ]; then
  cred_reset
  cred_add URL "http://<your ZimaOS IP>:7434"
  cred_add USER admin
  cred_add PASSWORD "$(cat "$PWFILE")"
  cred_note "Also saved in /DATA/AppData/cronicle/data/.admin_password"
  cred_note "Change it under My Account, then delete that file."
  /usr/local/lib/icestore/credentials.sh http://127.0.0.1:3012/ &
fi

exec /usr/local/bin/docker-entrypoint.sh "$@"
