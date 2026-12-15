#!/bin/sh
# IceStore start script for Home Assistant.
#
# Home Assistant runs on the host network, so its web page is on the port in
# configuration.yaml (8123 unless set). IceStore gives it 7276:
#   - No configuration.yaml yet (a new install): write upstream's default
#     configuration (homeassistant/config.py, DEFAULT_CONFIG) plus
#     http: server_port: 7276, and the empty automation, script and scene
#     files upstream makes.
#   - configuration.yaml without an http: section: add one with the port.
#   - An http: section already there: left alone. If it has no
#     server_port, Home Assistant uses 8123; the log says so.
# Then upstream's /init (s6-overlay) starts Home Assistant as PID 1.
set -eu

CONFIG=${HA_CONFIG:-/config}
PORT=7276
YAML=$CONFIG/configuration.yaml
log() { echo "[icestore] $*"; }

# server_port set inside the top-level http: block?
http_has_port() {
  awk '/^http:/ {inside=1; next} /^[^[:space:]#]/ {inside=0} inside && /^[[:space:]]+server_port:/ {found=1} END {exit !found}' "$YAML"
}

mkdir -p "$CONFIG"
if [ ! -f "$YAML" ]; then
  # Written to a temp file and moved, so a stop half way leaves no
  # half-written configuration.yaml.
  cat > "$YAML.icestore-tmp" <<YAML
# Loads default set of integrations. Do not remove.
default_config:

# Load frontend themes from the themes folder
frontend:
  themes: !include_dir_merge_named themes

automation: !include automations.yaml
script: !include scripts.yaml
scene: !include scenes.yaml

# IceStore: the web page's port. The app uses the host network, so this is
# the port you open (http://<your ZimaOS IP>:$PORT).
http:
  server_port: $PORT
YAML
  mv "$YAML.icestore-tmp" "$YAML"
  log "first start: wrote configuration.yaml with the web page on port $PORT."
elif ! grep -q '^http:' "$YAML"; then
  printf '\n# IceStore: the web page'"'"'s port (host network).\nhttp:\n  server_port: %s\n' "$PORT" >> "$YAML"
  log "added http: server_port: $PORT to configuration.yaml."
elif ! http_has_port; then
  log "configuration.yaml has an http: section without server_port, so Home Assistant uses port 8123. Add 'server_port: $PORT' under http: to use $PORT."
fi
# The files upstream's default configuration includes, on every start, so an
# interrupted first start can't leave one missing.
[ -f "$CONFIG/automations.yaml" ] || printf '[]' > "$CONFIG/automations.yaml"
[ -f "$CONFIG/scripts.yaml" ] || : > "$CONFIG/scripts.yaml"
[ -f "$CONFIG/scenes.yaml" ] || : > "$CONFIG/scenes.yaml"
mkdir -p "$CONFIG/themes"

echo "[icestore] Home Assistant: open http://<your ZimaOS IP>:$PORT and create your account (no default login)."
exec "$@"
