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
needs_login() {
  ts status --json 2>/dev/null | grep -Eq '"BackendState": *"(NeedsLogin|NoState)"'
}

web_ui() {
  i=0
  until [ -S "$TS_SOCKET" ] || [ "$i" -ge 120 ]; do sleep 1; i=$((i + 1)); done
  webclient_on=0
  while :; do
    mode=--readonly
    case "${TAILSCALE_WEB_READONLY:-false}" in
      true|1|yes) ;;
      *) needs_login && mode= ;;
    esac
    if [ -n "$mode" ] && [ "$webclient_on" = 0 ] && ! needs_login; then
      # The full web client on the tailnet address, port 5252.
      ts set --webclient=true 2>/dev/null && webclient_on=1
    fi
    if [ -n "$mode" ]; then label=read-only; else label="with the Log in button"; fi
    log "web UI on http://<your ZimaOS IP>:$TAILSCALE_WEB_PORT, $label"
    # shellcheck disable=SC2086
    ts web --listen "0.0.0.0:$TAILSCALE_WEB_PORT" $mode &
    pid=$!
    if [ -z "$mode" ]; then
      # Switch to read-only as soon as the login is done.
      while kill -0 "$pid" 2>/dev/null; do
        sleep 5
        needs_login || { kill "$pid" 2>/dev/null; break; }
      done
    fi
    wait "$pid" 2>/dev/null || true
    sleep 2
  done
}
web_ui &

exec "$@"
