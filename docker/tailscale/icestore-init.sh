#!/bin/sh
# IceStore start script for Tailscale.
#
# 1. Tidies the TS_* settings: ZimaOS passes a variable someone left empty as
#    an empty string, and containerboot reads some empty values as real ones
#    (an empty TS_ROUTES clears the routes, an empty TS_USERSPACE means
#    userspace networking). Blank means "use the default" here.
# 2. Starts `tailscale web` in the background on TAILSCALE_WEB_PORT (7264):
#    with a Log in button while the server isn't logged in, read-only (status
#    only) once it is. Changing settings from the web UI happens on the
#    tailnet address (http://<tailscale IP>:5252), behind Tailscale's own
#    sign-in check.
# 3. Hands over to upstream's containerboot, which runs tailscaled and logs in.
set -eu

log() { echo "[icestore] $*"; }

# Blank = the image default (set in the Dockerfile).
[ -n "${TS_STATE_DIR:-}" ] || TS_STATE_DIR=/var/lib/tailscale
[ -n "${TS_SOCKET:-}" ] || TS_SOCKET=/tmp/tailscaled.sock
[ -n "${TS_USERSPACE:-}" ] || TS_USERSPACE=false
[ -n "${TS_AUTH_ONCE:-}" ] || TS_AUTH_ONCE=true
[ -n "${TAILSCALE_WEB_PORT:-}" ] || TAILSCALE_WEB_PORT=7264
export TS_STATE_DIR TS_SOCKET TS_USERSPACE TS_AUTH_ONCE

# Blank = not set at all, so containerboot uses its own default.
for v in TS_AUTHKEY TS_AUTH_KEY TS_HOSTNAME TS_ROUTES TS_ACCEPT_DNS \
         TS_EXTRA_ARGS TS_TAILSCALED_EXTRA_ARGS; do
  eval "val=\${$v:-}"
  [ -n "$val" ] || unset "$v"
done

mkdir -p "$TS_STATE_DIR"

if [ -z "${TS_AUTHKEY:-}${TS_AUTH_KEY:-}" ] && [ ! -s "$TS_STATE_DIR/tailscaled.state" ]; then
  log "first start: not logged in yet. Open the web UI on port $TAILSCALE_WEB_PORT and click Log in,"
  log "or open the login link printed below (AuthURL). You can also set TS_AUTHKEY in the app settings."
fi

ts() { tailscale --socket="$TS_SOCKET" "$@"; }

# The login page has no password, so anyone on the home network could press
# Log in and sign this server in to their own tailnet. It is only offered
# while the server isn't logged in; once it is, the page switches to
# read-only (status only), and settings are changed at
# http://<tailscale IP>:5252, behind Tailscale's own check.
# Prints "login" (not logged in), "status" (logged in) or nothing when the
# state can't be read; then the current mode is kept.
wanted_mode() {
  st=$(ts status --json 2>/dev/null | sed -n 's/.*"BackendState": *"\([A-Za-z]*\)".*/\1/p' | head -n 1)
  case "$st" in
    NeedsLogin|NoState) echo login ;;
    Running|Stopped|Starting|NeedsMachineAuth) echo status ;;
  esac
}

web_ui() {
  i=0
  until [ -S "$TS_SOCKET" ] || [ "$i" -ge 120 ]; do sleep 1; i=$((i + 1)); done
  readonly_always=0
  case "${TAILSCALE_WEB_READONLY:-false}" in true|1|yes) readonly_always=1 ;; esac
  webclient_on=0
  current=
  until [ -n "$current" ]; do current=$(wanted_mode); [ -n "$current" ] || sleep 1; done
  while :; do
    if [ "$current" = login ] && [ "$readonly_always" = 0 ]; then
      mode= label="with the Log in button"
    else
      mode=--readonly label=read-only
    fi
    log "web UI on http://<your ZimaOS IP>:$TAILSCALE_WEB_PORT, $label"
    # shellcheck disable=SC2086
    ts web --listen "0.0.0.0:$TAILSCALE_WEB_PORT" $mode &
    pid=$!
    # Watch the login state every second in both modes: close the login page
    # as soon as the server is logged in, bring it back if the login is lost
    # (key expired, logged out), and keep trying to turn on the full web
    # client on the tailnet address (port 5252) once logged in.
    while kill -0 "$pid" 2>/dev/null; do
      sleep 1
      now=$(wanted_mode)
      [ -n "$now" ] || continue
      if [ "$now" = status ] && [ "$webclient_on" = 0 ]; then
        ts set --webclient=true 2>/dev/null && webclient_on=1
      fi
      [ "$now" = login ] && webclient_on=0
      if [ "$now" != "$current" ]; then
        current=$now
        [ "$readonly_always" = 1 ] || { kill "$pid" 2>/dev/null; break; }
      fi
    done
    wait "$pid" 2>/dev/null || true
    sleep 1
  done
}

web_ui &

exec "$@"
