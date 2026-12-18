#!/bin/sh
# IceStore start script for ente-mcp.
#
# ente-mcp speaks MCP over stdio only, needs a one-time interactive
# `ente-mcp login` and has no web page. This script puts it on the network:
#
#   nginx    :8080  (published)  status page on /, the login page on /login/,
#                                and the MCP paths /mcp, /sse, /messages/
#   mcp-proxy 127.0.0.1:8081     runs `ente-mcp serve` as its stdio child and
#                                serves it as streamable HTTP and SSE
#   ttyd     127.0.0.1:8082      a browser terminal that runs `ente-mcp login`
#                                (through ente-mcp-login, which retries)
#
# nginx sends Host 127.0.0.1 to mcp-proxy, so its DNS-rebinding check passes
# whatever address people use (IP, hostname, a reverse proxy); the Bearer
# token below is what keeps others out of the MCP paths. The login page has
# no password: it can only sign this app in to an Ente account, never show
# one, and a browser password prompt in front of a web terminal broke the
# login for people (some browsers don't send it on the WebSocket).
#
# mcp-proxy starts once the secrets file exists, and is restarted whenever it
# changes (a new login) or when it exits (an expired session, for one).
#
# Settings (blank or missing = default):
#   ENTE_MCP_AUTH_TOKEN  blank: a token made on first start, kept in
#                        /data/state/auth-token and shown in the CREDENTIALS
#                        box. A value: that token. "off": no token at all.
#   ENTE_API             your self-hosted museum, read by `ente-mcp login`
#                        (it is then saved in the secrets file).
#   ENTE_MCP_ALBUMS, ENTE_MCP_EXCLUDE_ALBUMS, ENTE_MCP_INCLUDE_HIDDEN,
#   ENTE_MCP_DOWNLOAD_DIR  read by ente-mcp itself.
set -eu

DATA=${AIO_DATA:-/data}
RUN=${AIO_RUN:-/run/ente-mcp}
APP_PORT=7278          # the published port, for the addresses shown to people
LISTEN=8080
PROXY_PORT=8081
TTYD_PORT=8082

LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

# ZimaOS passes a variable someone left empty as an empty string; empty means
# "use the default" for every path ente-mcp reads.
[ -n "${ENTE_MCP_SECRETS:-}" ] || ENTE_MCP_SECRETS=$DATA/config/ente-mcp/secrets.json
[ -n "${ENTE_MCP_DEVICE_KEY_FILE:-}" ] || ENTE_MCP_DEVICE_KEY_FILE=$DATA/device-key/device.key
[ -n "${ENTE_MCP_DOWNLOAD_DIR:-}" ] || ENTE_MCP_DOWNLOAD_DIR=/downloads
export ENTE_MCP_SECRETS ENTE_MCP_DEVICE_KEY_FILE ENTE_MCP_DOWNLOAD_DIR
SECRETS_FILE=$ENTE_MCP_SECRETS

umask 077
mkdir -p "$DATA/state" "${HOME:-$DATA/home}" "$(dirname "$SECRETS_FILE")" \
  "$(dirname "$ENTE_MCP_DEVICE_KEY_FILE")" "$RUN/www"
# ente-mcp refuses a secrets or key file that others can read.
chmod 700 "$DATA/state" "$(dirname "$SECRETS_FILE")" "$(dirname "$ENTE_MCP_DEVICE_KEY_FILE")"
for f in "$SECRETS_FILE" "$ENTE_MCP_DEVICE_KEY_FILE"; do
  [ ! -f "$f" ] || chmod 600 "$f"
done
# nginx's workers (not root) read the status page.
chmod 755 "$RUN" "$RUN/www"

# ---- access token -----------------------------------------------------------
TOKEN_FILE=$DATA/state/auth-token
random_hex() { head -c "$1" /dev/urandom | od -An -tx1 | tr -d ' \n'; }
case ${ENTE_MCP_AUTH_TOKEN:-} in
  off|OFF|Off|none|false)
    TOKEN=""
    log "ENTE_MCP_AUTH_TOKEN is off: anyone who can reach port $APP_PORT can read your photos." ;;
  "")
    if [ ! -s "$TOKEN_FILE" ]; then
      printf '%s' "$(random_hex 24)" > "$TOKEN_FILE.tmp"
      mv "$TOKEN_FILE.tmp" "$TOKEN_FILE"
      log "first start: made this install's access token ($TOKEN_FILE)."
    fi
    TOKEN=$(cat "$TOKEN_FILE") ;;
  *)
    TOKEN=$ENTE_MCP_AUTH_TOKEN
    case $TOKEN in
      *[!A-Za-z0-9._~+/=-]*)
        log "ENTE_MCP_AUTH_TOKEN may only use letters, digits and . _ ~ + / = -"
        exit 1 ;;
    esac ;;
esac
# Not passed on to ente-mcp (mcp-proxy drops its own MCP_PROXY_AUTH_TOKEN).
unset ENTE_MCP_AUTH_TOKEN
# Private from here on only where ente-mcp asks for it (it writes its secrets
# and key with mode 600 itself); downloads stay readable in the Files app.
umask 022
mkdir -p "$ENTE_MCP_DOWNLOAD_DIR" || log "cannot create $ENTE_MCP_DOWNLOAD_DIR; downloads will fail."

logged_in() { [ -s "$SECRETS_FILE" ]; }

# ---- status page ------------------------------------------------------------
write_page() {
  if logged_in; then
    state='<p class="ok">Logged in. Your MCP server is running.</p>'
  else
    state='<p class="warn">Not logged in yet. Open the <a href="login/">login page</a> and sign in to Ente.</p>'
  fi
  if [ -n "$TOKEN" ]; then
    auth='<p>Every request needs the header <code>Authorization: Bearer &lt;token&gt;</code>. The token is in the app&#39;s logs, in the box marked CREDENTIALS.</p>'
  else
    auth='<p class="warn">The access token is off. Anyone who can reach this port can read your photos.</p>'
  fi
  cat > "$RUN/www/index.html.tmp" <<EOF
<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>ente-mcp</title>
<style>
body{font:16px/1.5 system-ui,sans-serif;max-width:46rem;margin:2rem auto;padding:0 1rem;color:#222}
code{background:#f1f1f1;padding:.1rem .3rem;border-radius:4px;word-break:break-all}
.ok{color:#11702c;font-weight:600}.warn{color:#9a5b00;font-weight:600}
a.button{display:inline-block;background:#1d4ed8;color:#fff;padding:.5rem 1rem;border-radius:6px;text-decoration:none}
</style></head><body>
<h1>ente-mcp</h1>
<p>A read-only MCP server for your Ente Photos library. There is nothing to click here: add it to your AI app instead.</p>
$state
<p><a class="button" href="login/">Log in to Ente</a> (again, if your session ended)</p>
<h2>Addresses for your AI app</h2>
<ul>
<li>Streamable HTTP: <code><span class="base"></span>/mcp</code></li>
<li>SSE (older apps): <code><span class="base"></span>/sse</code></li>
</ul>
$auth
<script>for(const e of document.querySelectorAll('.base'))e.textContent=location.origin;</script>
</body></html>
EOF
  mv "$RUN/www/index.html.tmp" "$RUN/www/index.html"
  chmod 644 "$RUN/www/index.html"
}

# ---- nginx ------------------------------------------------------------------
write_nginx() {
  if logged_in; then
    mcp='proxy_pass http://127.0.0.1:'"$PROXY_PORT"';'
    health="location = /icestore-health { proxy_pass http://127.0.0.1:$PROXY_PORT/healthz; proxy_set_header Host 127.0.0.1:$PROXY_PORT;${TOKEN:+ proxy_set_header Authorization \"Bearer $TOKEN\";} }"
  else
    mcp='default_type text/plain; return 503 "ente-mcp is not logged in yet. Open the login page at /login/ first.\n";'
    health='location = /icestore-health { default_type text/plain; return 200 "waiting for login\n"; }'
  fi
  cat > "$RUN/nginx.conf.tmp" <<EOF
worker_processes 1;
pid $RUN/nginx.pid;
error_log stderr warn;
daemon off;
events { worker_connections 256; }
http {
  access_log off;
  server_tokens off;
  client_body_temp_path $RUN/body;
  proxy_temp_path $RUN/proxy;
  map \$http_upgrade \$connection_upgrade { default upgrade; '' ''; }
  server {
    listen $LISTEN;
    location = / { root $RUN/www; try_files /index.html =404; default_type text/html; add_header Cache-Control no-store; }
    $health
    location /login/ {
      proxy_pass http://127.0.0.1:$TTYD_PORT;
      proxy_http_version 1.1;
      proxy_set_header Host \$host;
      proxy_set_header Upgrade \$http_upgrade;
      proxy_set_header Connection \$connection_upgrade;
      proxy_read_timeout 1h;
    }
    location = /login { return 301 login/; }
    location ~ ^/(mcp|sse|messages/|status) {
      $mcp
      proxy_http_version 1.1;
      proxy_set_header Host 127.0.0.1:$PROXY_PORT;
      proxy_set_header Connection "";
      proxy_buffering off;
      proxy_cache off;
      proxy_request_buffering off;
      proxy_read_timeout 24h;
      proxy_send_timeout 24h;
      client_max_body_size 16m;
    }
    location / { return 404; }
  }
}
EOF
  mv "$RUN/nginx.conf.tmp" "$RUN/nginx.conf"
}

# ---- processes --------------------------------------------------------------
NGINX_PID=""
TTYD_PID=""
PROXY_PID=""

start_nginx() {
  nginx -c "$RUN/nginx.conf" &
  NGINX_PID=$!
}

reload_nginx() {
  if [ -n "$NGINX_PID" ] && kill -0 "$NGINX_PID" 2>/dev/null; then
    kill -HUP "$NGINX_PID"
  else
    start_nginx
  fi
}

start_ttyd() {
  ttyd -d 3 -i 127.0.0.1 -p "$TTYD_PORT" -b /login -W \
    -t titleFixed="Ente MCP login" -t fontSize=15 -t disableLeaveAlert=true \
    /usr/local/bin/ente-mcp-login &
  TTYD_PID=$!
}

start_proxy() {
  # --pass-environment hands ENTE_MCP_* and the paths above to ente-mcp;
  # mcp-proxy leaves MCP_PROXY_AUTH_TOKEN out. With a token, any web origin
  # may call it (browser-based MCP clients); without one, only localhost.
  if [ -n "$TOKEN" ]; then
    MCP_PROXY_AUTH_TOKEN=$TOKEN mcp-proxy --host 127.0.0.1 --port "$PROXY_PORT" \
      --pass-environment --allow-origin '*' -- /usr/local/bin/ente-mcp serve &
  else
    mcp-proxy --host 127.0.0.1 --port "$PROXY_PORT" \
      --pass-environment -- /usr/local/bin/ente-mcp serve &
  fi
  PROXY_PID=$!
  log "MCP server starting (ente-mcp syncs your library's metadata first; big libraries take a while)."
}

stop_proxy() {
  if [ -n "$PROXY_PID" ]; then
    kill "$PROXY_PID" 2>/dev/null || true
    wait "$PROXY_PID" 2>/dev/null || true
    PROXY_PID=""
  fi
}

stop_all() {
  stop_proxy
  for p in "$TTYD_PID" "$NGINX_PID"; do [ -z "$p" ] || kill "$p" 2>/dev/null || true; done
  wait 2>/dev/null || true
  exit 0
}
trap stop_all TERM INT

# Changes when the secrets file is written again (a new login) or removed.
secrets_stamp() { stat -c '%Y %s %i' "$SECRETS_FILE" 2>/dev/null || echo none; }

# ---- CREDENTIALS banner -----------------------------------------------------
cred_reset
cred_add "MCP URL" "http://<your ZimaOS IP>:$APP_PORT/mcp"
cred_add "SSE URL" "http://<your ZimaOS IP>:$APP_PORT/sse"
if [ -n "$TOKEN" ]; then
  cred_add "TOKEN" "$TOKEN"
  cred_note "Send it as the header Authorization: Bearer <TOKEN>."
  cred_note "Log in to Ente at http://<your ZimaOS IP>:$APP_PORT/login/"
else
  cred_note "Access token is off (ENTE_MCP_AUTH_TOKEN=off)."
  cred_note "Log in to Ente at http://<your ZimaOS IP>:$APP_PORT/login/"
fi

[ "${AIO_DRY_RUN:-}" != 1 ] || { write_page; write_nginx; log "dry run: done"; exit 0; }

write_page
write_nginx
start_nginx
start_ttyd

# The loop below acts on changes from here on; start the MCP server now if
# the login is already there. (A reload right after start would send nginx a
# HUP before it can handle one, which stops it.)
STAMP=$(secrets_stamp)
if logged_in; then
  log "logged in to Ente (secrets in $SECRETS_FILE)."
  start_proxy
else
  log "not logged in yet. Open http://[ZIMAOS-IP-ADDRESS]:$APP_PORT/login/ and sign in to Ente,"
  log "or run: docker exec -it ente-mcp ente-mcp login"
fi
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:$LISTEN/icestore-health" &

FAILS=0
while :; do
  if ! kill -0 "$NGINX_PID" 2>/dev/null; then
    log "nginx stopped; restarting it."
    start_nginx
  fi
  if ! kill -0 "$TTYD_PID" 2>/dev/null; then
    log "login page stopped; restarting it."
    start_ttyd
  fi

  now=$(secrets_stamp)
  if [ "$now" != "$STAMP" ]; then
    STAMP=$now
    stop_proxy
    FAILS=0
    write_page
    write_nginx
    reload_nginx
    if logged_in; then
      log "Ente login found; (re)starting the MCP server."
      start_proxy
    else
      log "waiting for an Ente login."
    fi
  elif logged_in && ! kill -0 "$PROXY_PID" 2>/dev/null; then
    wait "$PROXY_PID" 2>/dev/null || true
    FAILS=$((FAILS + 1))
    log "MCP server stopped. If the log above says AUTH_FAILED or no secrets, log in again at /login/. Restarting it."
    # Back off while it keeps failing (up to a minute), so the log stays readable.
    n=$((FAILS * 5)); [ "$n" -le 60 ] || n=60
    sleep "$n" &
    wait $! || true
    start_proxy
  fi

  sleep 5 &
  wait $! || true
done
