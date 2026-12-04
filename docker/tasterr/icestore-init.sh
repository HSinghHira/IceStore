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

# ---- sign-in settings ----
# Tasterr quietly treats a URL without http(s):// as unset, and a URL without
# its API key as off; with nothing left it only shows "Sign-in is currently
# unavailable." Fix the easy mistakes here and say in the log what is on.
trim() { local v=$1; v=${v#"${v%%[![:space:]]*}"}; v=${v%"${v##*[![:space:]]}"}; printf '%s' "$v"; }
for v in SEERR_INTERNAL_URL SEERR_EXTERNAL_URL JELLYFIN_INTERNAL_URL \
         SEERR_API_KEY JELLYFIN_API_KEY PLEX_SERVER_ID TMDB_API_KEY; do
  [ -n "${!v:-}" ] || continue
  val=$(trim "${!v}")
  case $v in
    *_URL)
      case $val in
        *"[ZIMAOS-IP-ADDRESS]"*)
          log "$v still has [ZIMAOS-IP-ADDRESS] in it: put your ZimaOS IP there, like http://192.168.1.20:5055. Ignoring it for now."
          unset "$v"; continue ;;
        http://*|https://*) ;;
        *) log "$v=$val has no http:// in front; using http://$val"
           val="http://$val" ;;
      esac
      val=${val%/}
      case $val in
        *://localhost*|*://127.*|*://0.0.0.0*)
          log "WARNING: $v=$val points at the Tasterr container itself, not your server. Use your ZimaOS IP instead." ;;
      esac ;;
  esac
  if [ -n "$val" ]; then export "$v=$val"; else unset "$v"; fi
done

seerr=off; plex=off; jellyfin=off
if [ -n "${SEERR_INTERNAL_URL:-}" ] && [ -n "${SEERR_API_KEY:-}" ]; then
  seerr="on ($SEERR_INTERNAL_URL)"; plex="on (through Seerr)"
elif [ -n "${SEERR_INTERNAL_URL:-}" ]; then
  seerr="off: SEERR_API_KEY is empty (Seerr > Settings > General > API Key)"
elif [ -n "${SEERR_API_KEY:-}" ]; then
  seerr="off: SEERR_INTERNAL_URL is empty"
fi
[ -z "${PLEX_SERVER_ID:-}" ] || plex="on (server $PLEX_SERVER_ID)"
if [ -n "${JELLYFIN_INTERNAL_URL:-}" ] && [ -n "${JELLYFIN_API_KEY:-}" ]; then
  jellyfin="on ($JELLYFIN_INTERNAL_URL)"
elif [ -n "${JELLYFIN_INTERNAL_URL:-}${JELLYFIN_API_KEY:-}" ]; then
  jellyfin="off: needs both JELLYFIN_INTERNAL_URL and JELLYFIN_API_KEY"
fi
log "sign-in: Seerr $seerr; Plex $plex; Jellyfin $jellyfin"
case "$seerr$plex$jellyfin" in
  *on*) ;;
  *) log "NO SIGN-IN IS SET UP, so Tasterr shows \"Sign-in is currently unavailable\"."
     log "In the app settings, set SEERR_INTERNAL_URL (like http://192.168.1.20:5055) and SEERR_API_KEY,"
     log "or PLEX_SERVER_ID, or JELLYFIN_INTERNAL_URL and JELLYFIN_API_KEY, then restart." ;;
esac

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
