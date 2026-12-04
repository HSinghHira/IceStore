#!/bin/bash
# IceStore start script for Tasterr. Runs as root, once per start:
#
#   - TASTERR_SECRET_KEY: set in the app settings wins; blank means the one
#     in /data/secrets.env, made on first start. Changing it later makes
#     linked Plex, Seerr and Trakt accounts unreadable (members re-link).
#   - Every other blank variable is dropped, so Tasterr uses its default
#     (ZimaOS passes settings left empty as empty strings, and Tasterr
#     refuses to start on an empty PLEX_SERVER_ID, TASTERR_SIGN_IN_METHODS,
#     TASTERR_WATCH_HISTORY_DAYS and others).
#   - /data belongs to the image's app user; Tasterr then runs as that user,
#     as upstream's image does.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
log() { echo "[icestore] $*"; }

mkdir -p "$DATA"

# ---- per-install secret ----
umask 077
touch "$SECRETS"
if ! grep -q '^TASTERR_SECRET_KEY=.' "$SECRETS"; then
  key=$(python -c 'import secrets; print(secrets.token_urlsafe(32))')
  [ -n "$key" ] || { log "could not make TASTERR_SECRET_KEY"; exit 1; }
  grep -v '^TASTERR_SECRET_KEY=' "$SECRETS" > "$SECRETS.tmp" || true
  echo "TASTERR_SECRET_KEY=$key" >> "$SECRETS.tmp"
  mv "$SECRETS.tmp" "$SECRETS"
  log "first start: made TASTERR_SECRET_KEY in /data/secrets.env (back it up)"
fi
if [ -z "${TASTERR_SECRET_KEY:-}" ]; then
  TASTERR_SECRET_KEY=$(sed -n 's/^TASTERR_SECRET_KEY=//p' "$SECRETS" | head -n 1)
fi
export TASTERR_SECRET_KEY
umask 022

# ---- every other blank variable: Tasterr's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

# The image's own paths; keep the database in the data folder.
export DATABASE_PATH=$DATA/tasterr.db
[ -n "${TMDB_API_KEY:-}" ] || log "TMDB_API_KEY is empty: add your TMDB API key in the app settings, or Tasterr has nothing to show."

chown -R app:app "$DATA"

# Run as app (the image's USER). setpriv is not in the slim image, so drop
# to it with Python, which is.
exec python -c '
import os, pwd, sys
p = pwd.getpwnam("app")
os.setgroups([])
os.setgid(p.pw_gid)
os.setuid(p.pw_uid)
os.environ["HOME"] = p.pw_dir
os.execvp(sys.argv[1], sys.argv[1:])
' "$@"
