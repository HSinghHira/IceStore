#!/bin/sh
# IceStore start script for Music Assistant.
#
# Music Assistant runs on the host network, so its web page is on the port
# in /data/settings.json (8095 unless set). IceStore gives it 7652:
#   - No settings.json yet (a new install): write one that only holds
#     core.webserver.values.bind_port = 7652. Music Assistant fills in
#     everything else on its first start.
#   - settings.json without a web port: add it.
#   - A port already there (set in Settings, Core, Webserver): left alone.
# Then upstream's entrypoint starts the server.
set -eu

DATA=${MA_DATA:-/data}
PORT=7652
FILE=$DATA/settings.json
log() { echo "[icestore] $*"; }

mkdir -p "$DATA"
if [ ! -s "$FILE" ]; then
  # Written to a temp file and moved, so a stop half way leaves no
  # half-written settings.json.
  printf '{\n  "core": {\n    "webserver": {\n      "domain": "webserver",\n      "values": {\n        "bind_port": %s\n      }\n    }\n  }\n}\n' "$PORT" > "$FILE.icestore-tmp"
  mv "$FILE.icestore-tmp" "$FILE"
  log "first start: web page on port $PORT (settings.json)."
else
  python3 - "$FILE" "$PORT" <<'PY'
import json, os, sys
path, port = sys.argv[1], int(sys.argv[2])
with open(path) as f:
    data = json.load(f)
web = data.setdefault("core", {}).setdefault("webserver", {"domain": "webserver"})
values = web.setdefault("values", {})
if values.get("bind_port"):
    print(f"[icestore] web page port from settings.json: {values['bind_port']}")
else:
    web.setdefault("domain", "webserver")
    values["bind_port"] = port
    tmp = path + ".icestore-tmp"
    with open(tmp, "w") as f:
        json.dump(data, f, indent=2)
    os.replace(tmp, path)
    print(f"[icestore] set the web page port to {port} in settings.json")
PY
fi

log "Music Assistant: open http://<your ZimaOS IP>:$PORT and create your account on the first visit."
exec "$@"
