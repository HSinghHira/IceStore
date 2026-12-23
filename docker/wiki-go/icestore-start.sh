#!/bin/sh
# IceStore start script for Wiki-Go. Runs as root.
#
# First start (no config.yaml yet): Wiki-Go is run once to write its
# default config.yaml, then stopped. Its admin / admin login gets a
# per-install password (kept in /wiki/data/.admin_password) and
# allow_insecure_cookies is turned on for plain http.
# Every start: /wiki/data goes to Wiki-Go's user (appuser), the
# CREDENTIALS box is printed while the password file exists, and Wiki-Go
# runs as appuser.
set -eu

DATA=/wiki/data
CONF=$DATA/config.yaml
PWFILE=$DATA/.admin_password
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
chown -R appuser:appgroup "$DATA"
cd /wiki

if [ ! -s "$CONF" ]; then
  log "first start: writing Wiki-Go's default config"
  setpriv --reuid=appuser --regid=appgroup --init-groups ./wiki-go >/tmp/wiki-go-first.log 2>&1 &
  pid=$!
  i=0
  until grep -q '^users:' "$CONF" 2>/dev/null; do
    i=$((i + 1))
    if [ "$i" -gt 60 ] || ! kill -0 "$pid" 2>/dev/null; then
      cat /tmp/wiki-go-first.log >&2
      echo "[icestore] Wiki-Go did not write $CONF" >&2
      exit 1
    fi
    sleep 0.5
  done
  sleep 1
  kill "$pid" 2>/dev/null || true
  wait "$pid" 2>/dev/null || true

  pass=$(openssl rand -hex 12 2>/dev/null || head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n')
  hash=$(htpasswd -nbBC 12 admin "$pass" | cut -d: -f2- | tr -d '\n' | sed 's/^\$2y\$/$2a$/')
  # Only the admin entry upstream writes, the line after "username: admin".
  awk -v h="$hash" '
    /^[[:space:]]*- username: admin$/ { print; inadmin = 1; next }
    inadmin && /^[[:space:]]*password: / { sub(/password: .*/, "password: " h); inadmin = 0 }
    { print }
  ' "$CONF" > "$CONF.new"
  sed -i 's/^\([[:space:]]*allow_insecure_cookies:\) false$/\1 true/' "$CONF.new"
  mv "$CONF.new" "$CONF"
  (umask 077; printf '%s\n' "$pass" > "$PWFILE")
  chown appuser:appgroup "$CONF" "$PWFILE"
  log "first start: admin password made"
fi

if [ "${AIO_DRY_RUN:-}" = "1" ]; then
  echo "[icestore] dry run: config ready, stopping"
  exit 0
fi

if [ -s "$PWFILE" ]; then
  cred_reset
  cred_add URL "http://<your ZimaOS IP>:7430"
  cred_add USER admin
  cred_add PASSWORD "$(cat "$PWFILE")"
  cred_note "Also saved in /DATA/AppData/wiki-go/data/.admin_password"
  cred_note "Change it in Wiki-Go's settings, then delete that file."
  /usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/ &
fi

exec setpriv --reuid=appuser --regid=appgroup --init-groups "$@"
