#!/bin/sh
# IceStore start script for GoAccess. Runs as root, once per start:
#   - serves /data/report on port 8080 with BusyBox httpd;
#   - waits until the log file(s) in LOG_FILE exist (a note page is shown
#     until then);
#   - runs goaccess in real-time HTML mode, keeping its data in /data/db.
# Settings (blank means the default):
#   LOG_FILE    log file path(s), wildcards allowed   (/logs/access.log)
#   LOG_FORMAT  COMBINED, VCOMBINED, COMMON, CADDY, CLOUDFRONT, ... or a
#               custom format string                   (COMBINED)
#   WS_PORT     WebSocket port, inside = outside       (7504)
#   GOACCESS_ARGS  extra goaccess options
set -eu
log() { echo "[icestore] $*"; }

LOG_FILE=${LOG_FILE:-/logs/access.log}
LOG_FORMAT=${LOG_FORMAT:-COMBINED}
WS_PORT=${WS_PORT:-7504}
REPORT=/data/report
mkdir -p "$REPORT" /data/db /logs

[ -s "$REPORT/index.html" ] || cat > "$REPORT/index.html" <<HTML
<!doctype html><meta charset="utf-8"><meta http-equiv="refresh" content="10">
<title>GoAccess</title>
<body style="font-family:sans-serif;max-width:40em;margin:4em auto">
<h1>GoAccess is waiting for a log file</h1>
<p>Put your web server's access log at <code>$LOG_FILE</code> (the app's
<code>logs</code> folder), or set <code>LOG_FILE</code> in the app settings
to a log under <code>/zimaos-data</code> (your /DATA folder). This page reloads by itself.</p>
HTML

httpd -f -p 8080 -h "$REPORT" &

[ -z "${AIO_DRY_RUN:-}" ] || exit 0

# Wildcards in LOG_FILE are expanded here on purpose.
found() { for f in $LOG_FILE; do [ -f "$f" ] && return 0; done; return 1; }
if ! found; then
  log "no log file at $LOG_FILE yet; waiting for it"
  until found; do sleep 15; done
fi
files=""
for f in $LOG_FILE; do [ -f "$f" ] && files="$files $f"; done
log "reading$files ($LOG_FORMAT)"

# shellcheck disable=SC2086
exec /usr/bin/goaccess $files \
  --log-format="$LOG_FORMAT" \
  -o "$REPORT/index.html" \
  --real-time-html --port="$WS_PORT" \
  --persist --restore --db-path=/data/db \
  ${GOACCESS_ARGS:-} "$@"
