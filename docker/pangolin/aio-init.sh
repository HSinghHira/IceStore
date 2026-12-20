#!/bin/bash
# First thing that runs in the container. Makes secrets, writes Pangolin's and
# Traefik's config from the app settings, then hands over to supervisord.
set -euo pipefail

DATA=${AIO_DATA:-/data}
ROOTFS=${AIO_ROOTFS:-/opt/rootfs}
META=${AIO_META:-/opt/meta}
RUN=${AIO_RUN:-/run/aio}
HOSTS=${AIO_HOSTS:-/etc/hosts}
NGINX_TPL=${AIO_NGINX_TPL:-/etc/nginx/aio.conf.tpl}
NGINX_OUT=${AIO_NGINX_OUT:-/etc/nginx/aio.conf}
GATEWAY_PORT=8080

# WireGuard ports. Pangolin tells Newt sites and clients to connect to these,
# so they are the same number inside and outside the container (compose
# publishes 7327/udp and 7328/udp as themselves).
WG_SITES_PORT=7327
WG_CLIENTS_PORT=7328

# Shared IceStore helpers (docker/_common/lib.sh): log, ensure_secret, secret,
# cred_add, prep_chroots.
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

# ---- the domain ----
# Pangolin only works on its own https domain: the dashboard, sign-in and
# every resource (app.example.com) are served by Traefik with Let's Encrypt
# certificates. PANGOLIN_DOMAIN is the dashboard's name, BASE_DOMAIN the
# domain resources are made under. Until they are set, Pangolin still starts
# (on the example names) and the local page says what to do.
PANGOLIN_DOMAIN=${PANGOLIN_DOMAIN:-pangolin.example.com}
BASE_DOMAIN=${BASE_DOMAIN:-example.com}
strip_host() { local h=${1#*://}; h=${h%%/*}; printf '%s' "${h,,}"; }
PANGOLIN_DOMAIN=$(strip_host "$PANGOLIN_DOMAIN")
BASE_DOMAIN=$(strip_host "$BASE_DOMAIN")
LETSENCRYPT_EMAIL=${LETSENCRYPT_EMAIL:-}
DASHBOARD_URL="https://$PANGOLIN_DOMAIN"
# Where Newt sites and clients send WireGuard traffic: the dashboard domain
# by default, as upstream's installer does. A DDNS name or IP also works.
GERBIL_ENDPOINT=$(strip_host "${GERBIL_ENDPOINT:-$PANGOLIN_DOMAIN}")

for h in "$PANGOLIN_DOMAIN" "$BASE_DOMAIN" "$GERBIL_ENDPOINT"; do
  [[ $h =~ ^[a-z0-9.:-]+$ ]] || { log "not a domain name: $h (PANGOLIN_DOMAIN, BASE_DOMAIN, GERBIL_ENDPOINT)"; exit 1; }
done
DOMAIN_SET=1
case "$PANGOLIN_DOMAIN $BASE_DOMAIN" in
  *example.com*|*"["*)
    DOMAIN_SET=0
    log "PANGOLIN_DOMAIN and BASE_DOMAIN are still the example ones: set them to your own domain in the app settings" ;;
esac
case $PANGOLIN_DOMAIN in
  *."$BASE_DOMAIN"|"$BASE_DOMAIN") ;;
  *) log "warning: PANGOLIN_DOMAIN ($PANGOLIN_DOMAIN) is not under BASE_DOMAIN ($BASE_DOMAIN)" ;;
esac
if [ -z "$LETSENCRYPT_EMAIL" ]; then
  log "LETSENCRYPT_EMAIL is empty: Let's Encrypt will still issue certificates, but can't warn you before they expire"
fi
log "Pangolin dashboard: $DASHBOARD_URL (resources under $BASE_DOMAIN, WireGuard endpoint $GERBIL_ENDPOINT)"

# ---- folders under /data ----
#   config/        Pangolin's config.yml, its SQLite database (config/db) and
#                  Gerbil's WireGuard key (config/key)
#   traefik/       Traefik's static and dynamic config (written on every start)
#   letsencrypt/   acme.json: the certificates and the Let's Encrypt account
STATE=$DATA/state
mkdir -p "$STATE/overrides" "$DATA/config" "$DATA/traefik" "$DATA/letsencrypt"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"
touch "$DATA/letsencrypt/acme.json"
chmod 600 "$DATA/letsencrypt/acme.json"

# SERVER_SECRET: Pangolin's server.secret (signs and encrypts its tokens).
# PANGOLIN_SETUP_TOKEN: the one-time token for the first admin account
# (Pangolin wants 32 lowercase letters or digits; 16 bytes of hex is that).
ensure_secret SERVER_SECRET 32
ensure_secret PANGOLIN_SETUP_TOKEN 16
SERVER_SECRET=$(secret SERVER_SECRET)
PANGOLIN_SETUP_TOKEN=$(secret PANGOLIN_SETUP_TOKEN)

# ---- hostnames from upstream's docker-compose, all pointed at 127.0.0.1 ----
if ! grep -q 'gerbil' "$HOSTS"; then
  echo "127.0.0.1 pangolin gerbil traefik" >> "$HOSTS"
fi

# ---- Pangolin's config.yml ----
# Written on every start from the app settings, so a change in ZimaOS takes
# effect after a restart. Set PANGOLIN_MANAGE_CONFIG=false to keep a
# config.yml you edit by hand (it is then written only when missing).
q() { jq -Rn --arg v "$1" '$v'; }
tf() { case ${1,,} in true|1|yes|on) echo true ;; *) echo false ;; esac; }
CONFIG=$DATA/config/config.yml
if [ "${PANGOLIN_MANAGE_CONFIG:-true}" != false ] || [ ! -f "$CONFIG" ]; then
  {
    echo "# Written by IceStore on every start from the app settings."
    echo "# Set PANGOLIN_MANAGE_CONFIG=false in the app settings to edit it by hand."
    echo "gerbil:"
    echo "    start_port: $WG_SITES_PORT"
    echo "    clients_start_port: $WG_CLIENTS_PORT"
    echo "    base_endpoint: $(q "$GERBIL_ENDPOINT")"
    echo "app:"
    echo "    dashboard_url: $(q "$DASHBOARD_URL")"
    echo "    log_level: $(q "${PANGOLIN_LOG_LEVEL:-info}")"
    echo "    telemetry:"
    echo "        anonymous_usage: $(tf "${PANGOLIN_TELEMETRY:-true}")"
    echo "domains:"
    echo "    domain1:"
    echo "        base_domain: $(q "$BASE_DOMAIN")"
    echo "server:"
    echo "    secret: $(q "$SERVER_SECRET")"
    echo "    cors:"
    echo "        origins: [$(q "$DASHBOARD_URL")]"
    echo '        methods: ["GET", "POST", "PUT", "DELETE", "PATCH"]'
    echo '        allowed_headers: ["X-CSRF-Token", "Content-Type"]'
    echo "        credentials: false"
    if [ -n "${EMAIL_SMTP_HOST:-}" ]; then
      echo "email:"
      echo "    smtp_host: $(q "$EMAIL_SMTP_HOST")"
      echo "    smtp_port: ${EMAIL_SMTP_PORT:-587}"
      echo "    smtp_user: $(q "${EMAIL_SMTP_USER:-}")"
      echo "    smtp_pass: $(q "${EMAIL_SMTP_PASS:-}")"
      echo "    no_reply: $(q "${EMAIL_NO_REPLY:-${EMAIL_SMTP_USER:-}}")"
    fi
    echo "flags:"
    echo "    require_email_verification: $(tf "${REQUIRE_EMAIL_VERIFICATION:-false}")"
    echo "    disable_signup_without_invite: $(tf "${DISABLE_SIGNUP_WITHOUT_INVITE:-true}")"
    echo "    disable_user_create_org: $(tf "${DISABLE_USER_CREATE_ORG:-false}")"
    echo "    allow_raw_resources: $(tf "${ALLOW_RAW_RESOURCES:-true}")"
  } > "$CONFIG.tmp"
  mv "$CONFIG.tmp" "$CONFIG"
  chmod 600 "$CONFIG"
else
  log "PANGOLIN_MANAGE_CONFIG=false: leaving config/config.yml as it is"
fi

# ---- Traefik's config (upstream's install/config/traefik, written every start) ----
# Changes from upstream: no dashboard API (its :8080 is the gateway's here),
# no HTTP/3 (only TCP 443 is published), logs to the container log.
BADGER_VERSION=${BADGER_VERSION:-v1.8.0}
{
  echo "providers:"
  echo "  http:"
  echo '    endpoint: "http://pangolin:3001/api/v1/traefik-config"'
  echo '    pollInterval: "5s"'
  echo "  file:"
  echo '    filename: "/etc/traefik/dynamic_config.yml"'
  echo "experimental:"
  echo "  plugins:"
  echo "    badger:"
  echo '      moduleName: "github.com/fosrl/badger"'
  echo "      version: $(q "$BADGER_VERSION")"
  echo "log:"
  echo "  level: $(q "${TRAEFIK_LOG_LEVEL:-INFO}")"
  echo '  format: "common"'
  echo "certificatesResolvers:"
  echo "  letsencrypt:"
  echo "    acme:"
  echo "      httpChallenge:"
  echo "        entryPoint: web"
  [ -n "$LETSENCRYPT_EMAIL" ] && echo "      email: $(q "$LETSENCRYPT_EMAIL")"
  echo '      storage: "/letsencrypt/acme.json"'
  echo "      caServer: $(q "${LETSENCRYPT_CA_SERVER:-https://acme-v02.api.letsencrypt.org/directory}")"
  echo "entryPoints:"
  echo "  web:"
  echo '    address: ":80"'
  echo "  websecure:"
  echo '    address: ":443"'
  echo "    transport:"
  echo "      respondingTimeouts:"
  echo '        readTimeout: "30m"'
  echo "    http:"
  echo "      tls:"
  echo '        certResolver: "letsencrypt"'
  echo "      encodedCharacters:"
  echo "        allowEncodedSlash: true"
  echo "        allowEncodedQuestionMark: true"
  echo "serversTransport:"
  echo "  insecureSkipVerify: true"
  echo "ping:"
  echo '  entryPoint: "web"'
} > "$DATA/traefik/traefik_config.yml"

D=$PANGOLIN_DOMAIN
cat > "$DATA/traefik/dynamic_config.yml" <<EOF
http:
  middlewares:
    badger:
      plugin:
        badger:
          disableForwardAuth: true
    redirect-to-https:
      redirectScheme:
        scheme: https

  routers:
    main-app-router-redirect:
      rule: "Host(\`$D\`)"
      service: next-service
      entryPoints:
        - web
      middlewares:
        - redirect-to-https
        - badger

    next-router:
      rule: "Host(\`$D\`) && !PathPrefix(\`/api/v1\`)"
      service: next-service
      entryPoints:
        - websecure
      middlewares:
        - badger
      tls:
        certResolver: letsencrypt

    api-router:
      rule: "Host(\`$D\`) && PathPrefix(\`/api/v1\`)"
      service: api-service
      entryPoints:
        - websecure
      middlewares:
        - badger
      tls:
        certResolver: letsencrypt

    ws-router:
      rule: "Host(\`$D\`)"
      service: api-service
      entryPoints:
        - websecure
      middlewares:
        - badger
      tls:
        certResolver: letsencrypt

  services:
    next-service:
      loadBalancer:
        servers:
          - url: "http://pangolin:3002"

    api-service:
      loadBalancer:
        servers:
          - url: "http://pangolin:3000"

tcp:
  serversTransports:
    pp-transport-v1:
      proxyProtocol:
        version: 1
    pp-transport-v2:
      proxyProtocol:
        version: 2
EOF

# ---- chroot services: the generic part is prep_chroots (lib.sh) ----
bind_data() {
  local src=$1 dst=$2
  mkdir -p "$dst"
  mountpoint -q "$dst" || mount --bind "$src" "$dst" \
    || log "warning: could not bind $src into $dst"
}
chroot_extra() {
  local d=$1 name=$2
  # APP-SPECIFIC: every service runs as root, as upstream's do.
  case $name in
    pangolin) bind_data "$DATA/config" "$d/app/config" ;;
    gerbil)   bind_data "$DATA/config" "$d/var/config" ;;
    traefik)  bind_data "$DATA/traefik" "$d/etc/traefik"
              bind_data "$DATA/letsencrypt" "$d/letsencrypt" ;;
  esac
  return 0
}
prep_chroots

# ---- gateway: the local page on the app's ZimaOS port ----
EXTRA_LISTEN=""
LANDING_FILE=$(dirname "$NGINX_OUT")/aio-landing.conf
if [ "$DOMAIN_SET" = 1 ]; then
  echo "return 302 $DASHBOARD_URL\$request_uri;" > "$LANDING_FILE"
else
  cat > "$LANDING_FILE" <<'LANDING'
return 200 "Pangolin is running, but it has no domain yet.\n\nPangolin only works on your own domain, over https. To finish setting it up:\n\n1. Point your domain (and *.your-domain) at your home's public IP in your DNS.\n\n2. On your router, forward TCP 80 to port 7325 and TCP 443 to port 7326 of this ZimaOS, and UDP 7327 and UDP 7328 to the same ports.\n\n3. Open the Pangolin app settings in ZimaOS and set PANGOLIN_DOMAIN (like pangolin.your-domain.com), BASE_DOMAIN (your-domain.com) and LETSENCRYPT_EMAIL, then save.\n\n4. When the app has restarted, this page sends you to your dashboard. The setup token for the first admin account is in the app's logs, in the box marked CREDENTIALS.\n";
LANDING
fi
sed_escape() { printf '%s' "$1" | sed -e 's/[\/&]/\\&/g'; }
sed -e "s/@GATEWAY_PORT@/$GATEWAY_PORT/g" -e "s/@EXTRA_LISTEN@/$EXTRA_LISTEN/g" \
    -e "s/@LANDING_FILE@/$(sed_escape "$LANDING_FILE")/g" \
    "$NGINX_TPL" > "$NGINX_OUT"

# ---- one env file per service: /run/aio/<service>.env ----
mkdir -p "$RUN"
umask 077
write_env() { local svc=$1; shift; printf '%s\n' "$@" > "$RUN/$svc.env"; }
pass_env() { env | grep -E "^($2)=." >> "$RUN/$1.env" || true; }
TZV="TZ=${TZ:-UTC}"

write_env pangolin "$TZV" \
  "PANGOLIN_SETUP_TOKEN=$PANGOLIN_SETUP_TOKEN"

write_env gerbil "$TZV" \
  "GERBIL_LOG_LEVEL=${GERBIL_LOG_LEVEL:-INFO}"

write_env traefik "$TZV"

# Files in /data/state/overrides/<service>.env are appended last, so users can
# change any service setting without rebuilding the image.
for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

# ---- CREDENTIALS banner, printed on every boot once Pangolin answers ----
cred_reset
cred_add DASHBOARD "$DASHBOARD_URL"
cred_add "SETUP TOKEN" "$PANGOLIN_SETUP_TOKEN"
cred_note "First visit: open $DASHBOARD_URL/auth/initial-setup and enter the setup token to make the admin account."
if [ "$DOMAIN_SET" = 0 ]; then
  cred_note "Set PANGOLIN_DOMAIN, BASE_DOMAIN and LETSENCRYPT_EMAIL in the app settings first: Pangolin only works on your own domain."
fi
cred_note "Router: forward TCP 80 -> 7325, TCP 443 -> 7326, UDP 7327 and UDP 7328 -> this ZimaOS."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
