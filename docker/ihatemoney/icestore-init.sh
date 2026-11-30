#!/bin/sh
# IceStore start script for I Hate Money. Makes this install's SECRET_KEY
# once and keeps it in /database, then hands over to upstream's entrypoint,
# which writes ihatemoney.cfg from the environment and starts gunicorn.
#   - A SECRET_KEY set in the app settings is used and saved.
#   - Blank, missing or upstream's "tralala": the saved one, or a new one.
set -eu

DIR=/database
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DIR"
f="$DIR/.icestore-secret-key"
case "${SECRET_KEY:-}" in
  ""|tralala) ;;
  *) (umask 077; printf '%s' "$SECRET_KEY" > "$f.tmp" && mv "$f.tmp" "$f") ;;
esac
if [ ! -s "$f" ]; then
  (umask 077; head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$f.tmp" && mv "$f.tmp" "$f")
  log "first start: made SECRET_KEY ($f)"
fi
SECRET_KEY=$(cat "$f")
export SECRET_KEY

# Upstream writes these into a Python file without quotes, so a setting
# left blank in ZimaOS would be a syntax error. Blank means the default.
: "${DEBUG:=False}"
: "${ACTIVATE_ADMIN_DASHBOARD:=False}"
: "${ACTIVATE_DEMO_PROJECT:=False}"
: "${ALLOW_PUBLIC_PROJECT_CREATION:=True}"
: "${MAIL_PORT:=25}"
: "${MAIL_USE_SSL:=False}"
: "${MAIL_USE_TLS:=False}"
: "${SESSION_COOKIE_SECURE:=False}"
: "${SHOW_ADMIN_EMAIL:=True}"
: "${SQLALCHEMY_TRACK_MODIFICATIONS:=False}"
: "${ENABLE_CAPTCHA:=False}"
: "${BABEL_DEFAULT_TIMEZONE:=${TZ:-UTC}}"
[ -n "$BABEL_DEFAULT_TIMEZONE" ] || BABEL_DEFAULT_TIMEZONE=UTC
export DEBUG ACTIVATE_ADMIN_DASHBOARD ACTIVATE_DEMO_PROJECT ALLOW_PUBLIC_PROJECT_CREATION \
  MAIL_PORT MAIL_USE_SSL MAIL_USE_TLS SESSION_COOKIE_SECURE SHOW_ADMIN_EMAIL \
  SQLALCHEMY_TRACK_MODIFICATIONS ENABLE_CAPTCHA BABEL_DEFAULT_TIMEZONE

exec "$@"
