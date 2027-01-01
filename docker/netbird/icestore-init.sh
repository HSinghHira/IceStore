#!/bin/bash
# IceStore start script for NetBird (server + dashboard in one container).
#
# On every start it:
#   1. makes this install's secrets once (relay secret, session cookie key,
#      database encryption key) and keeps them in /var/lib/netbird;
#   2. writes /etc/netbird/config.yaml for the combined netbird-server from
#      PUBLIC_URL, the way upstream's getting-started.sh does;
#   3. fills the dashboard's addresses in (the dashboard image's own
#      init_react_envs.sh, on a fresh copy of its files) and writes the nginx
#      gateway;
#   4. prints the address in a CREDENTIALS box, then runs supervisord.
set -euo pipefail

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

DATA=/var/lib/netbird
mkdir -p "$DATA" /etc/netbird /etc/nginx/http.d

# ---- PUBLIC_URL ----
PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:8775}
PUBLIC_URL=${PUBLIC_URL%/}
PLACEHOLDER=0
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL is still $PUBLIC_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings"
    PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost}
    PLACEHOLDER=1 ;;
esac
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (it is $PUBLIC_URL)"; exit 1 ;;
esac
SCHEME=${PUBLIC_URL%%://*}
HOSTPORT=${PUBLIC_URL#*://}
HOSTPORT=${HOSTPORT%%/*}
HOST=${HOSTPORT%:*}
[ "$HOST" = "$HOSTPORT" ] || PORT=${HOSTPORT##*:}
if [ -z "${PORT:-}" ]; then
  if [ "$SCHEME" = https ]; then PORT=443; else PORT=80; fi
fi
BASE="$SCHEME://$HOSTPORT"

STUN_PORT=${NETBIRD_STUN_PORT:-8776}
case $STUN_PORT in *[!0-9]*|"") log "NETBIRD_STUN_PORT must be a number"; exit 1 ;; esac

# ---- secrets, made once ----
SECRETS="$DATA/icestore-secrets.env"
( umask 077; touch "$SECRETS" )
ensure_b64 RELAY_AUTH_SECRET 32
ensure_b64 SESSION_COOKIE_KEY 32
ensure_b64 DATASTORE_KEY 32
[ "${NEW_DATASTORE_KEY:-0}" = 1 ] && log "made this install's secrets in $SECRETS (back this folder up)"
RELAY_AUTH_SECRET=$(secret RELAY_AUTH_SECRET)
RELAY_AUTH_SECRET=${RELAY_AUTH_SECRET%%=*}
SESSION_COOKIE_KEY=$(secret SESSION_COOKIE_KEY)
DATASTORE_KEY=$(secret DATASTORE_KEY)

LOG_LEVEL=${NETBIRD_LOG_LEVEL:-info}
case $LOG_LEVEL in debug|info|warn|error) ;; *) log "NETBIRD_LOG_LEVEL $LOG_LEVEL is not debug, info, warn or error; using info"; LOG_LEVEL=info ;; esac

# ---- config.yaml (written on every start, so PUBLIC_URL changes apply) ----
{
  cat <<YAML
# Written by the IceStore start script on every start. Change PUBLIC_URL and
# the NETBIRD_* variables in the app settings instead of editing this file.
server:
  listenAddress: "127.0.0.1:8081"
  exposedAddress: "$BASE"
  stunPorts:
    - $STUN_PORT
  metricsPort: 9090
  healthcheckAddress: "127.0.0.1:9000"
  logLevel: "$LOG_LEVEL"
  logFile: "console"
  authSecret: "$RELAY_AUTH_SECRET"
  dataDir: "$DATA"
  auth:
    issuer: "$BASE/oauth2"
    signKeyRefreshEnabled: true
    sessionCookieEncryptionKey: "$SESSION_COOKIE_KEY"
    dashboardRedirectURIs:
      - "$BASE/nb-auth"
      - "$BASE/nb-silent-auth"
    cliRedirectURIs:
      - "http://localhost:53000/"
YAML
  if [ "${NETBIRD_DISABLE_LOCAL_AUTH:-false}" = true ]; then
    echo "    localAuthDisabled: true"
  fi
  cat <<YAML
  reverseProxy:
    trustedHTTPProxies:
      - "127.0.0.1/32"
YAML
  TRUSTED=${NETBIRD_TRUSTED_PROXIES:-}
  for p in ${TRUSTED//,/ }; do echo "      - \"$p\""; done
  # Only nginx in this container (and the proxies named above) may set
  # X-Forwarded-For; without this NetBird trusts it from everyone.
  echo "    trustedPeers:"
  echo "      - \"127.0.0.1/32\""
  for p in ${TRUSTED//,/ }; do echo "      - \"$p\""; done
  cat <<YAML
  store:
    engine: "${NETBIRD_STORE_ENGINE:-sqlite}"
    encryptionKey: "$DATASTORE_KEY"
YAML
} > /etc/netbird/config.yaml.tmp
chmod 600 /etc/netbird/config.yaml.tmp
mv /etc/netbird/config.yaml.tmp /etc/netbird/config.yaml

# ---- nginx gateway ----
sed "s|@SCHEME@|$SCHEME|g" /opt/netbird/gateway.conf.tpl > /etc/nginx/http.d/default.conf
if [ "$PLACEHOLDER" = 1 ]; then
  # PUBLIC_URL still has the placeholder: the server runs on localhost, so
  # sign-in only works on the box itself. Everyone else gets a note.
  cat > /etc/nginx/http.d/guard.inc <<'NGX'
if ($host !~* "^(localhost|127\.0\.0\.1)$") {
    return 503 "NetBird needs its address first.\n\nOpen the NetBird app settings in your dashboard and set PUBLIC_URL, then save:\n- to the https address of your reverse proxy, like https://netbird.example.com (needed for the dashboard's sign-in), or\n- to http://$host:8775 to connect devices on your home network only.\n";
}
NGX
else
  : > /etc/nginx/http.d/guard.inc
fi

# Browsers only run the dashboard's sign-in on https or localhost
# (window.crypto.subtle). On a plain-http LAN address, dashboard pages show a
# note first; the API, gRPC and relay the NetBird apps use keep working.
case $HOST in localhost|127.0.0.1) LOCAL_HOST=1 ;; *) LOCAL_HOST=0 ;; esac
if [ "$SCHEME" = http ] && [ "$LOCAL_HOST" = 0 ]; then
  cat > /etc/nginx/http.d/https-note.inc <<'NGX'
location = /icestore-https-note {
    default_type text/html;
    add_header Cache-Control "no-store" always;
    alias /opt/netbird/https-note.html;
}
location = /icestore-continue {
    add_header Set-Cookie "netbird_http_ok=1; Path=/; Max-Age=31536000; SameSite=Lax" always;
    return 302 /;
}
NGX
  cat > /etc/nginx/http.d/https-note-redirect.inc <<'NGX'
if ($cookie_netbird_http_ok = "") {
    return 302 /icestore-https-note;
}
NGX
  log "PUBLIC_URL is plain http on $HOST: NetBird apps can connect, but the dashboard's sign-in needs https (see the note on the dashboard)"
else
  : > /etc/nginx/http.d/https-note.inc
  : > /etc/nginx/http.d/https-note-redirect.inc
fi

# ---- dashboard ----
rm -rf /usr/share/nginx/html
cp -a /opt/netbird/dashboard.dist /usr/share/nginx/html
export NETBIRD_MGMT_API_ENDPOINT="$BASE"
export NETBIRD_MGMT_GRPC_API_ENDPOINT="$BASE"
export AUTH_AUDIENCE=netbird-dashboard
export AUTH_CLIENT_ID=netbird-dashboard
export AUTH_CLIENT_SECRET=
export AUTH_AUTHORITY="$BASE/oauth2"
export USE_AUTH0=false
export AUTH_SUPPORTED_SCOPES="openid profile email groups"
export AUTH_REDIRECT_URI=/nb-auth
export AUTH_SILENT_REDIRECT_URI=/nb-silent-auth
export LETSENCRYPT_DOMAIN=none
/opt/netbird/init_react_envs.sh true >/tmp/dashboard-init.log 2>&1 || {
  cat /tmp/dashboard-init.log; log "the dashboard's setup script failed"; exit 1; }
nginx -t -q

if [ "${AIO_DRY_RUN:-0}" = 1 ]; then
  log "dry run: config written, not starting"
  exit 0
fi

# ---- CREDENTIALS banner ----
cred_reset
cred_add URL "$(cred_url "$BASE")"
cred_note "First visit: make the admin account on the page that opens (it is the owner of this NetBird)."
cred_note "Connect a device: netbird up --management-url $(cred_url "$BASE")"
if [ "$SCHEME" = http ] && [ "$LOCAL_HOST" = 0 ]; then
  cred_note "The dashboard's sign-in needs https: put a reverse proxy with your domain in front and set PUBLIC_URL to that https address."
fi
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/api/instance &

exec "$@"
