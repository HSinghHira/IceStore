#!/bin/sh
# IceStore start script for Ocular. Upstream needs GENESIS_JWT_SECRET and
# GENESIS_CREATE_USERS set by hand; this script makes both per install, keeps
# them in /data/icestore, and then hands over to upstream's /entrypoint.sh
# (which starts the genesis backend and Caddy).
#
#   - GENESIS_JWT_SECRET set (app settings): used as is. Blank: the one in
#     /data/icestore/jwt_secret, made on first start.
#   - GENESIS_CREATE_USERS set: used as is. Blank: ADMIN_USERNAME (default
#     admin) as an admin, with ADMIN_PASSWORD, or the password in
#     /data/icestore/admin_password, made on first start. Genesis only adds
#     users that don't exist yet, so this is safe on every start.
#   - Every numeric GENESIS_* setting left blank gets upstream's default:
#     genesis stops with a parse error on an empty number.
set -eu

DATA=/data
STATE=$DATA/icestore
log() { echo "[icestore] $*"; }

mkdir -p "$STATE" "$DATA/genesis"
umask 077

rand() { tr -dc 'A-Za-z0-9' < /dev/urandom | head -c "$1"; }

# ---- JWT secret ----
if [ -n "${GENESIS_JWT_SECRET:-}" ]; then
  :
elif [ -s "$STATE/jwt_secret" ]; then
  GENESIS_JWT_SECRET=$(cat "$STATE/jwt_secret")
else
  rand 64 > "$STATE/jwt_secret.tmp"
  mv "$STATE/jwt_secret.tmp" "$STATE/jwt_secret"
  GENESIS_JWT_SECRET=$(cat "$STATE/jwt_secret")
  log "first start: made this install's JWT secret in $STATE/jwt_secret"
fi
export GENESIS_JWT_SECRET

# ---- first admin ----
[ -n "${ADMIN_USERNAME:-}" ] || ADMIN_USERNAME=admin
PASSWORD_SET=${ADMIN_PASSWORD:-}
if [ -z "$PASSWORD_SET" ]; then
  if [ ! -s "$STATE/admin_password" ]; then
    rand 20 > "$STATE/admin_password.tmp"
    mv "$STATE/admin_password.tmp" "$STATE/admin_password"
    log "first start: made the admin password in $STATE/admin_password"
  fi
  ADMIN_PASSWORD=$(cat "$STATE/admin_password")
fi
if [ -z "${GENESIS_CREATE_USERS:-}" ]; then
  GENESIS_CREATE_USERS="${ADMIN_USERNAME}!:${ADMIN_PASSWORD}"
  CREATED_BY_US=1
  # The account is only made once; remember the password it was made with,
  # so the banner keeps showing the one that works.
  [ -s "$STATE/first_login" ] || printf '%s\n%s\n' "$ADMIN_USERNAME" "$ADMIN_PASSWORD" > "$STATE/first_login"
else
  CREATED_BY_US=0
fi
export GENESIS_CREATE_USERS

# ---- upstream defaults for blank settings ----
: "${GENESIS_JWT_TOKEN_EXPIRATION:=60}"
: "${GENESIS_JWT_COOKIE_ALLOW_HTTP:=true}"
: "${GENESIS_DB_PATH:=/data/genesis}"
: "${GENESIS_DATA_MAX_SIZE:=512}"
: "${GENESIS_KEYS_PER_USER:=2}"
: "${GENESIS_LOGIN_MAX_ATTEMPTS:=5}"
: "${GENESIS_LOGIN_LOCKOUT_DURATIONS:=1m,5m,15m,30m,1h}"
NAME_PATTERN='^[\w]{0,32}$'
: "${GENESIS_USERNAME_PATTERN:=$NAME_PATTERN}"
: "${GENESIS_KEY_PATTERN:=$NAME_PATTERN}"
export GENESIS_JWT_TOKEN_EXPIRATION GENESIS_JWT_COOKIE_ALLOW_HTTP GENESIS_DB_PATH \
  GENESIS_DATA_MAX_SIZE GENESIS_KEYS_PER_USER GENESIS_LOGIN_MAX_ATTEMPTS \
  GENESIS_LOGIN_LOCKOUT_DURATIONS GENESIS_USERNAME_PATTERN GENESIS_KEY_PATTERN

# ---- CREDENTIALS banner (docker/_common) ----
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7344"
if [ "$CREATED_BY_US" = 1 ]; then
  FIRST_USER=$(sed -n 1p "$STATE/first_login")
  FIRST_PASS=$(sed -n 2p "$STATE/first_login")
  if [ "$FIRST_USER" != "$ADMIN_USERNAME" ]; then
    # A new name makes a new admin account with the current password.
    FIRST_USER=$ADMIN_USERNAME
    FIRST_PASS=$ADMIN_PASSWORD
  fi
  cred_add USERNAME "$FIRST_USER"
  cred_add PASSWORD "$FIRST_PASS"
  if [ "$FIRST_PASS" != "$ADMIN_PASSWORD" ]; then
    cred_note "ADMIN_PASSWORD changed after the account was made, so it isn't used. Change passwords inside Ocular."
  fi
  if [ -z "$PASSWORD_SET" ] && [ "$FIRST_PASS" = "$ADMIN_PASSWORD" ]; then
    cred_note "Also saved in /DATA/AppData/ocular/data/icestore/admin_password"
  fi
  cred_note "Change the password in Ocular after you sign in; this one only sets up the first account."
else
  cred_note "Sign in with a user from your GENESIS_CREATE_USERS setting."
fi
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/health &

exec "$@"
