#!/bin/bash
# IceStore start script for Onetime Secret. Runs as root, once per start:
#
#   - /data/secrets.env: the SECRET key, made on first start. A SECRET set in
#     the app settings wins. Back it up: without it stored secrets can't be
#     read.
#   - REDIS_URL points at the Redis inside this container.
#   - HOST: blank means localhost:7591 (links then show localhost).
#   - SSL and SESSION_COOKIE_SECURE: blank means false, for plain http on
#     your network (upstream refuses to write its session cookie otherwise).
#   - Every other blank variable is dropped, so the app uses its default
#     (ZimaOS passes settings left empty as empty strings).
#
# Then supervisord runs Redis and Onetime Secret (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/redis"
chown appuser:appuser "$DATA" "$DATA/redis"
umask 077
touch "$SECRETS"
ensure_secret SECRET 32
umask 022

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
[ -n "${SECRET:-}" ] || SECRET=$(secret SECRET)
[ -n "${HOST:-}" ] || HOST=localhost:7591
[ -n "${SSL:-}" ] || SSL=false
[ -n "${SESSION_COOKIE_SECURE:-}" ] || SESSION_COOKIE_SECURE=false
REDIS_URL=redis://127.0.0.1:6379/0
export SECRET HOST SSL SESSION_COOKIE_SECURE REDIS_URL

cred_reset
cred_add URL "http://<your ZimaOS IP>:7591"
cred_note "No sign-in is needed to share a secret. To make an admin (colonel) account, run in the app's terminal:"
cred_note "bin/ots customers create you@example.com --role colonel"

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
