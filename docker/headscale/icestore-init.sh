#!/bin/sh
# IceStore start script for Headscale + Headplane.
#   - HEADSCALE_SERVER_URL is the address Tailscale clients log in to. It
#     must be a real address; while it still holds the placeholder, a small
#     page on the web port says how to set it, and nothing else starts.
#   - First start: writes /data/headscale/config.yaml (SQLite, ACL policy
#     kept in the database so Headplane can edit it, MagicDNS on), a cookie
#     secret for Headplane and an API key for signing in to Headplane.
#   - Every start: puts HEADSCALE_SERVER_URL into config.yaml, writes
#     Headplane's config, runs `headscale serve` (restarted if it stops),
#     then runs Headplane in the foreground.
set -eu

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

HS=/data/headscale
HP=/data/headplane
mkdir -p "$HS" "$HP" /var/run/headscale

# ZimaOS passes settings left empty as empty strings; drop them so the
# defaults apply.
for v in $(env | sed -n 's/^\([A-Z][A-Z0-9_]*\)=$/\1/p'); do
  case $v in PATH|HOME) ;; *) unset "$v" ;; esac
done

URL=${HEADSCALE_SERVER_URL:-}
URL=${URL%/}
case $URL in
  http://*|https://*) case $URL in *'[ZIMAOS-IP-ADDRESS]'*) URL= ;; esac ;;
  *) URL= ;;
esac
if [ -z "$URL" ]; then
  log "HEADSCALE_SERVER_URL is not set. In the ZimaOS app settings set it to"
  log "http://<your ZimaOS IP>:7027 (or https://headscale.example.com behind a"
  log "reverse proxy), save, and the app restarts with it."
  mkdir -p /tmp/guard/admin
  cat > /tmp/guard/index.html <<'HTML'
<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width">
<title>Headscale: one more step</title>
<body style="font:16px/1.5 system-ui,sans-serif;max-width:40rem;margin:3rem auto;padding:0 1rem">
<h1>One more step</h1>
<p>Headscale needs the address your Tailscale devices will use to reach it.</p>
<ol>
<li>In ZimaOS, open this app's settings.</li>
<li>Set <b>HEADSCALE_SERVER_URL</b> to <code>http://YOUR-ZIMAOS-IP:7027</code>
(for example <code>http://192.168.1.20:7027</code>), or to
<code>https://headscale.example.com</code> if a reverse proxy with your domain
points at port 7027.</li>
<li>Save. The app restarts and this page becomes the Headplane dashboard.</li>
</ol>
</body>
HTML
  cp /tmp/guard/index.html /tmp/guard/admin/index.html
  exec httpd -f -p 3000 -h /tmp/guard
fi

# ---- Headscale config (first start only; Headplane edits it later) ----
CONF=$HS/config.yaml
if [ ! -s "$CONF" ]; then
  cat > "$CONF" <<YAML
# Written by IceStore on the first start. Headplane's DNS and settings pages
# edit this file. server_url is set from HEADSCALE_SERVER_URL on every start.
# All keys: https://github.com/juanfont/headscale/blob/main/config-example.yaml
server_url: $URL
listen_addr: 0.0.0.0:8080
metrics_listen_addr: 127.0.0.1:9090
grpc_listen_addr: 127.0.0.1:50443
grpc_allow_insecure: false

noise:
  private_key_path: /data/headscale/noise_private.key

prefixes:
  v4: 100.64.0.0/10
  v6: fd7a:115c:a1e0::/48
  allocation: sequential

derp:
  server:
    enabled: false
  urls:
    - https://controlplane.tailscale.com/derpmap/default
  paths: []
  auto_update_enabled: true
  update_frequency: 3h

disable_check_updates: true

database:
  type: sqlite
  sqlite:
    path: /data/headscale/db.sqlite
    write_ahead_log: true

log:
  level: info
  format: text

policy:
  mode: database

dns:
  magic_dns: true
  base_domain: tailnet.home.arpa
  override_local_dns: true
  nameservers:
    global:
      - 1.1.1.1
      - 1.0.0.1
  search_domains: []
  extra_records: []

unix_socket: /var/run/headscale/headscale.sock
unix_socket_permission: "0770"

logtail:
  enabled: false

taildrop:
  enabled: true
YAML
  log "first start: wrote $CONF"
fi
# Keep the file's server_url in step with the app setting (Headplane shows it).
sed -i "s|^server_url:.*|server_url: $URL|" "$CONF"

# ---- Headplane secrets ----
if [ ! -s "$HP/cookie_secret" ]; then
  # exactly 32 characters, as Headplane wants
  (umask 077; head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$HP/cookie_secret")
  log "first start: made Headplane's cookie secret"
fi

# ---- Headscale, kept running ----
(
  while :; do
    headscale serve || true
    log "headscale stopped; starting it again in 3 seconds"
    sleep 3
  done
) &

i=0
until wget -q -O /dev/null http://127.0.0.1:8080/health 2>/dev/null; do
  i=$((i + 1))
  [ "$i" -lt 60 ] || { log "headscale did not answer on :8080 within 60 seconds"; exit 1; }
  sleep 1
done

# The API key Headplane and its users sign in with (valid ~10 years; make
# more, or expire this one, in Headplane under Settings).
if [ ! -s "$HP/api_key" ]; then
  key=$(headscale apikeys create --expiration 3650d 2>/dev/null | tail -n 1 | tr -d ' \r\n')
  [ -n "$key" ] || { log "could not make a Headscale API key"; exit 1; }
  (umask 077; printf '%s' "$key" > "$HP/api_key")
  log "first start: made the API key for signing in to Headplane"
fi
API_KEY=$(cat "$HP/api_key")

# ---- Headplane config (rewritten on every start) ----
host=${URL#*://}; host=${host%%/*}
case $host in \[*) host=${host%%]*}] ;; *) host=${host%%:*} ;; esac
cat > "$HP/config.yaml" <<YAML
# Written by IceStore on every start; change settings with HEADPLANE_*
# variables in the app settings (see the app's Variables tab).
server:
  host: "0.0.0.0"
  port: 3000
  base_url: "http://$host:7026"
  cookie_secret_path: "/data/headplane/cookie_secret"
  cookie_secure: false
  data_path: "/data/headplane"
headscale:
  url: "http://127.0.0.1:8080"
  public_url: "$URL"
  config_path: "/etc/headscale/config.yaml"
  api_key: "$API_KEY"
integration:
  agent:
    enabled: false
  proc:
    enabled: true
YAML
chmod 600 "$HP/config.yaml"
export HEADPLANE_CONFIG_PATH="$HP/config.yaml"
export HEADPLANE_LOAD_ENV_OVERRIDES=true

cred_reset
cred_add URL "$(cred_url "http://$host:7026/admin")"
cred_add "API KEY" "$API_KEY"
cred_note "Open the URL and paste the API key to sign in to Headplane."
cred_note "Tailscale devices log in with: tailscale up --login-server $(cred_url "$URL")"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:3000/admin/healthz &

cd /app
exec /nodejs/bin/node /app/build/server/index.js
