#!/bin/bash
# IceStore start script for Grist. Runs as root; upstream's own entrypoint
# then gives /persist to the grist user and drops to it.
#
#   - /persist/icestore/secrets.env: GRIST_SESSION_SECRET (upstream's
#     fallback is the same fixed string for every install) and
#     GRIST_BOOT_KEY (opens the admin panel at /admin), made on the first
#     start. Values set in the app settings win.
#   - Every blank variable is dropped, so the default is used.
set -euo pipefail

DATA=${ICESTORE_DATA:-/persist/icestore}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"
command -v openssl >/dev/null 2>&1 || openssl() { od -An -tx1 -N"$3" /dev/urandom | tr -d ' \n'; }

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
chmod 700 "$DATA"
chmod 600 "$SECRETS"
ensure_secret SESSION_SECRET 32
ensure_secret BOOT_KEY 16
[ -n "${GRIST_SESSION_SECRET:-}" ] || GRIST_SESSION_SECRET=$(secret SESSION_SECRET)
[ -n "${GRIST_BOOT_KEY:-}" ] || GRIST_BOOT_KEY=$(secret BOOT_KEY)
[ -n "$GRIST_SESSION_SECRET" ] && [ -n "$GRIST_BOOT_KEY" ] || { log "could not make the secrets"; exit 1; }
export GRIST_SESSION_SECRET GRIST_BOOT_KEY

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: session secret ${#GRIST_SESSION_SECRET} chars, boot key ${#GRIST_BOOT_KEY} chars"
  exit 0
fi

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7205"
cred_add ADMIN_PANEL "http://[ZIMAOS-IP-ADDRESS]:7205/admin?boot-key=$GRIST_BOOT_KEY"
cred_note "No sign-in by default: everyone who opens the page works as ${GRIST_DEFAULT_EMAIL:-the default user}."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:8484/status" &

exec "$@"
