#!/bin/bash
# IceStore start script for Red-DiscordBot.
#  1. Make the folders in /data and, on the first start, the Red instance
#     "icestore" (JSON storage in /data/red), with upstream's own redbot-setup.
#  2. Start the status page (BusyBox httpd on 8080).
#  3. Run Red as PUID:PGID with the settings from the app's variables, and
#     start it again when it stops: at once after [p]restart (exit code 26),
#     after 30 seconds after an error. After [p]shutdown it stays off until
#     the app is restarted.
# The bot token is read by Red itself from RED_TOKEN, so it never shows in
# the process list.
set -euo pipefail

DATA=/data
RED_DATA=$DATA/red
STATE=/run/icestore/red.state
CONSOLE=/run/icestore/console.log
PUID=${PUID:-1000}
PGID=${PGID:-1000}
INSTANCE=${RED_INSTANCE:-icestore}

log() { echo "[icestore] $*"; }
setstate() { # key value: one line per key in $STATE, read by the status page
  local tmp="$STATE.tmp"
  { grep -v "^$1=" "$STATE" 2>/dev/null || true; printf '%s=%s\n' "$1" "$2"; } > "$tmp"
  mv "$tmp" "$STATE"
}
is_true() { case "${1,,}" in 1|true|yes|on) return 0 ;; *) return 1 ;; esac; }
as_user() { setpriv --reuid="$PUID" --regid="$PGID" --clear-groups "$@"; }

mkdir -p "$RED_DATA" "$HOME" "$XDG_CONFIG_HOME" /run/icestore
: > "$STATE"; : > "$CONSOLE"
chown -R "$PUID:$PGID" "$DATA"
chown "$PUID:$PGID" "$CONSOLE"

# A token that is empty or still the CHANGEME placeholder counts as not set.
case "${RED_TOKEN:-}" in ""|CHANGEME|changeme) unset RED_TOKEN; token=no ;; *) token=yes ;; esac
setstate token "$token"
setstate prefix "${RED_PREFIX:-}"

if [ ! -s "$XDG_CONFIG_HOME/Red-DiscordBot/config.json" ] || \
   ! grep -q "\"$INSTANCE\"" "$XDG_CONFIG_HOME/Red-DiscordBot/config.json"; then
  log "making the Red instance '$INSTANCE' in $RED_DATA"
  as_user redbot-setup --no-prompt --instance-name "$INSTANCE" --data-path "$RED_DATA" --backend json
fi

[ "${AIO_DRY_RUN:-}" = 1 ] && { log "dry run: stopping before Red starts"; exit 0; }

busybox httpd -f -p 8080 -h /usr/local/share/icestore-status &
log "status page on port 8080"

# Command line from the app's variables. RED_PREFIX may hold several prefixes
# separated by spaces; RED_CO_OWNERS several user IDs.
args=(--no-prompt)
for p in ${RED_PREFIX:-}; do args+=(--prefix "$p"); done
[ -n "${RED_OWNER:-}" ] && args+=(--owner "$RED_OWNER")
[ -n "${RED_CO_OWNERS:-}" ] && args+=(--co-owner ${RED_CO_OWNERS})
is_true "${RED_MENTIONABLE:-false}" && args+=(--mentionable)
is_true "${RED_TEAM_MEMBERS_ARE_OWNERS:-false}" && args+=(--team-members-are-owners)
is_true "${RED_DEBUG:-false}" && args+=(--debug)
# shellcheck disable=SC2206
[ -n "${RED_EXTRA_ARGS:-}" ] && args+=(${RED_EXTRA_ARGS})

child=
stop() {
  log "stopping Red"
  [ -n "$child" ] && kill -TERM "$child" 2>/dev/null && wait "$child" 2>/dev/null || true
  exit 0
}
trap stop TERM INT

if [ "$token" = no ] && ! grep -q '"token"' "$RED_DATA/core/settings.json" 2>/dev/null; then
  log "RED_TOKEN is not set. Put your Discord bot token in RED_TOKEN in the app settings and restart the app."
  setstate running waiting-token
  wait
fi

while :; do
  # Keep the console copy small: it is only for the status page.
  tail -n 500 "$CONSOLE" > "$CONSOLE.tmp" 2>/dev/null && cat "$CONSOLE.tmp" > "$CONSOLE"; rm -f "$CONSOLE.tmp"
  log "starting Red $(redbot --version 2>/dev/null | tail -n 1 | awk '{print $NF}') (instance $INSTANCE)"
  setstate running yes
  as_user redbot "$INSTANCE" "${args[@]}" > >(tee -a "$CONSOLE") 2>&1 &
  child=$!
  set +e; wait "$child"; code=$?; set -e
  child=
  setstate last_exit "$code"
  case "$code" in
    26) log "Red asked to restart; starting it again" ;;
    0)  log "Red was shut down ([p]shutdown). Restart the app to start it again."
        setstate running shutdown
        wait ;;
    78) log "Red stopped because of a setting (exit code 78; often a missing or wrong token or prefix). Trying again in 60 seconds."
        setstate running error; sleep 60 & wait $! ;;
    *)  log "Red stopped with exit code $code. Trying again in 30 seconds."
        setstate running error; sleep 30 & wait $! ;;
  esac
done
