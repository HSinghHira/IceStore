#!/bin/bash
# IceStore: the container's command. Upstream's entrypoint runs it after the
# screen and noVNC are up, as the PUID user, under tini -g.
#
#   - Keeps the setup page (dashboard.py, port 7080) running.
#   - Starts the bot (python3 main.py) with the settings saved on the page
#     applied over the app settings (dashboard.py env), in a subshell, so a
#     setting removed on the page falls back to the app settings next time.
#   - The bot gets its own process group (setsid), so stopping it stops its
#     Chrome too. Its output goes to the container log and to
#     $RUN/bot.log, which the page reads.
#   - The page asks for a new start by writing $RUN/request (apply: new
#     settings, no claim run now; run: claim now) and sending SIGTERM to the
#     bot's group.
#   - The bot ending by itself with an error: started again after 30 seconds.
#     Ending by itself cleanly (nothing scheduled, RUN_ONCE): the page stays
#     up and the bot waits for Run now.
set -u

LIB=/usr/local/lib/icestore
RUN=${ICESTORE_RUN:-/tmp/icestore-fgc}
LOG=$RUN/bot.log
REQ=$RUN/request
PIDF=$RUN/bot.pid
export ICESTORE_RUN=$RUN

mkdir -p "$RUN"
: > "$LOG"
rm -f "$REQ" "$PIDF"

say() { echo "[icestore] $*" | tee -a "$LOG"; }

# The setup page, started again if it ever stops.
(
  while :; do
    python3 "$LIB/dashboard.py" serve
    echo "[icestore] setup page stopped; starting it again in 3 seconds"
    sleep 3
  done
) &
page=$!

bot=
stopping=0
on_term() {
  stopping=1
  [ -n "$bot" ] && kill -TERM -- "-$bot" 2>/dev/null
}
trap on_term TERM INT

start_bot() {
  rm -f "$REQ"
  case $1 in
    run) say "bot starting: claim run requested on the page" ;;
    apply) say "bot starting: settings saved on the page" ;;
    *) say "bot starting" ;;
  esac
  (
    eval "$(python3 "$LIB/dashboard.py" env)"
    case $1 in
      run) export RUN_ON_STARTUP=true ;;
      apply) export RUN_ON_STARTUP=false ;;
    esac
    unset DASHBOARD_PASSWORD ICESTORE_RUN
    exec setsid python3 main.py
  ) > >(tee -a "$LOG") 2>&1 &
  bot=$!
  echo "$bot" > "$PIDF"
}

# Waits until the bot has ended; returns its exit code.
wait_bot() {
  local code
  # A trapped SIGTERM ends wait early, with the bot still running: wait on.
  wait "$bot"
  code=$?
  while kill -0 "$bot" 2>/dev/null; do
    wait "$bot"
    code=$?
  done
  return "$code"
}

# Sleeps up to $1 seconds, waking early for a request or a stop.
pause() {
  local i=0
  while [ "$i" -lt "$1" ] && [ "$stopping" = 0 ] && [ ! -s "$REQ" ]; do
    sleep 1 &
    wait $!
    i=$((i + 1))
  done
}

mode=boot
while :; do
  start_bot "$mode"
  wait_bot
  code=$?
  rm -f "$PIDF"
  [ "$stopping" = 1 ] && break
  if [ -s "$REQ" ]; then
    mode=$(cat "$REQ")
    continue
  fi
  if [ "$code" != 0 ]; then
    say "the bot stopped with an error (exit $code); starting it again in 30 seconds"
    pause 30
    [ "$stopping" = 1 ] && break
    mode=$(cat "$REQ" 2>/dev/null || echo boot)
    continue
  fi
  say "the bot stopped by itself (nothing more scheduled). Press Run now on the page, or restart the app."
  until [ -s "$REQ" ] || [ "$stopping" = 1 ]; do pause 3600; done
  [ "$stopping" = 1 ] && break
  mode=$(cat "$REQ")
done

kill "$page" 2>/dev/null
pkill -f "$LIB/dashboard.py" 2>/dev/null
exit 0
