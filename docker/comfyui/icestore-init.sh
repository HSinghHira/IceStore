#!/bin/bash
# IceStore start script for ComfyUI. Gets /data ready (model folders, custom
# nodes, ComfyUI-Manager settings), reinstalls the Python packages your
# custom nodes need after an update, prints the CREDENTIALS banner, then
# starts ComfyUI on port 8188 with /data as its base folder.
set -euo pipefail

DATA=${AIO_DATA:-/data}
APP=${COMFYUI_APP:-/app}
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

# ZimaOS passes a setting someone left empty as an empty string: blank means
# "use the default", here and below.
is_true() { case ${1,,} in 1|true|yes|on) return 0 ;; *) return 1 ;; esac; }
COMFYUI_MANAGER=${COMFYUI_MANAGER:-true}
COMFYUI_MANAGER_NETWORK_MODE=${COMFYUI_MANAGER_NETWORK_MODE:-personal_cloud}
COMFYUI_MANAGER_SECURITY_LEVEL=${COMFYUI_MANAGER_SECURITY_LEVEL:-normal}
COMFYUI_INSTALL_NODE_REQS=${COMFYUI_INSTALL_NODE_REQS:-true}
COMFYUI_MULTI_USER=${COMFYUI_MULTI_USER:-false}
COMFYUI_PREVIEW_METHOD=${COMFYUI_PREVIEW_METHOD:-auto}
COMFYUI_ARGS=${COMFYUI_ARGS:-}

# ---- folders: everything ComfyUI writes lives in /data ----
mkdir -p "$DATA/models" "$DATA/custom_nodes" "$DATA/input" "$DATA/output" \
         "$DATA/user" "$DATA/temp"
# Upstream's model folders and the model config files (models/configs/*.yaml,
# needed by older checkpoints). --update=none never overwrites a file you changed; new
# folders from a ComfyUI update appear on the next start.
cp -a --update=none "$APP/models/." "$DATA/models/"
# websocket_image_save.py ships in upstream's custom_nodes (an API helper).
[ -e "$DATA/custom_nodes/websocket_image_save.py" ] || \
  cp -a "$APP/custom_nodes/websocket_image_save.py" "$DATA/custom_nodes/" 2>/dev/null || true

# ---- ComfyUI-Manager settings (user/__manager/config.ini) ----
# Only network_mode and security_level are set here; every other setting you
# change in the Manager is kept. personal_cloud lets the Manager install
# custom nodes when ComfyUI is opened from another device on your network.
MANAGER_DIR=$DATA/user/__manager
mkdir -p "$MANAGER_DIR"
python3 - "$MANAGER_DIR/config.ini" "${COMFYUI_MANAGER_NETWORK_MODE,,}" "${COMFYUI_MANAGER_SECURITY_LEVEL,,}" <<'PY'
import configparser, os, sys
path, mode, level = sys.argv[1:4]
cfg = configparser.ConfigParser()
cfg.optionxform = str
if os.path.exists(path):
    cfg.read(path)
if not cfg.has_section("default"):
    cfg.add_section("default")
cfg["default"]["network_mode"] = mode
cfg["default"]["security_level"] = level
tmp = path + ".tmp"
with open(tmp, "w") as f:
    cfg.write(f)
os.replace(tmp, path)
PY

# ---- the command line ----
# Extra flags from the app settings (split on spaces, no quoting) go first:
# argparse keeps the last value, so the address, port and data folder set
# after them always win and the data stays in /data.
# COMFYUI_PREVIEW_METHOD is only a default, so a --preview-method in
# COMFYUI_ARGS still wins.
args=(--preview-method "$COMFYUI_PREVIEW_METHOD")
if [ -n "$COMFYUI_ARGS" ]; then
  read -r -a extra <<< "$COMFYUI_ARGS"
  args+=("${extra[@]}")
fi
args+=(--listen 0.0.0.0 --port 8188 --base-directory "$DATA" --cpu --disable-auto-launch)
is_true "$COMFYUI_MANAGER" && args+=(--enable-manager)
is_true "$COMFYUI_MULTI_USER" && args+=(--multi-user)

# ---- CREDENTIALS banner, printed once ComfyUI answers ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:7258"
cred_note "ComfyUI has no sign-in. Only use it on your home network."
cred_note "Put models in /DATA/AppData/comfyui/data/models (checkpoints/, loras/, ...)."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "would run: python main.py ${args[*]}"
  cat "$MANAGER_DIR/config.ini"
  log "dry run finished"
  exit 0
fi

# ---- Python packages for your custom nodes ----
# Custom nodes live in /data, but the packages they need are installed into
# the image's Python, so a new image (an update) starts without them. Each
# node's requirements.txt is installed once per container; a failure is
# logged and ComfyUI starts anyway.
if is_true "$COMFYUI_INSTALL_NODE_REQS"; then
  DONE=/opt/venv/.icestore-node-reqs
  touch "$DONE"
  for req in "$DATA"/custom_nodes/*/requirements.txt; do
    [ -f "$req" ] || continue
    sum="$(sha256sum "$req" | cut -c1-64) $req"
    grep -qxF "$sum" "$DONE" && continue
    log "installing Python packages for custom node $(basename "$(dirname "$req")")"
    if pip install -r "$req"; then
      echo "$sum" >> "$DONE"
    else
      log "pip failed for $req; that custom node may not load"
    fi
  done
fi

/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8188/system_stats &

cd "$APP"
log "starting ComfyUI: python main.py ${args[*]}"
exec python3 main.py "${args[@]}"
