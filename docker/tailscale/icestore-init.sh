#!/bin/sh
# IceStore start script for Tailscale.
#
# 1. Tidies the TS_* settings: ZimaOS passes a variable someone left empty as
#    an empty string, and containerboot reads some empty values as real ones
#    (an empty TS_ROUTES clears the routes, an empty TS_USERSPACE means
#    userspace networking). Blank means "use the default" here.
# 2. Starts `tailscale web` in the background on TAILSCALE_WEB_PORT (7263),
#    in its login mode: it shows this device's status and a Log in button.
#    Changing settings from the web UI happens on the tailnet address
#    (http://<tailscale IP>:5252), behind Tailscale's own sign-in check.
# 3. Hands over to upstream's containerboot, which runs tailscaled and logs in.
set -eu

log() { echo "[icestore] $*"; }

# Blank = the image default (set in the Dockerfile).
[ -n "${TS_STATE_DIR:-}" ] || TS_STATE_DIR=/var/lib/tailscale
[ -n "${TS_SOCKET:-}" ] || TS_SOCKET=/tmp/tailscaled.sock
[ -n "${TS_USERSPACE:-}" ] || TS_USERSPACE=false
[ -n "${TS_AUTH_ONCE:-}" ] || TS_AUTH_ONCE=true
[ -n "${TAILSCALE_WEB_PORT:-}" ] || TAILSCALE_WEB_PORT=7263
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

web_mode=
case "${TAILSCALE_WEB_READONLY:-false}" in
  true|1|yes) web_mode=--readonly ;;
esac

# The web UI needs tailscaled's socket; restart it if it ever stops.
web_ui() {
  i=0
  until [ -S "$TS_SOCKET" ] || [ "$i" -ge 120 ]; do sleep 1; i=$((i + 1)); done
  while :; do
    log "web UI on http://<your ZimaOS IP>:$TAILSCALE_WEB_PORT"
    # shellcheck disable=SC2086
    tailscale --socket="$TS_SOCKET" web --listen "0.0.0.0:$TAILSCALE_WEB_PORT" $web_mode || true
    log "web UI stopped; starting it again in 5 seconds"
    sleep 5
  done
}
web_ui &

exec "$@"
