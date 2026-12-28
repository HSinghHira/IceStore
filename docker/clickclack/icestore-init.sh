#!/bin/sh
# IceStore start script for ClickClack. Runs as root, once per start:
#   - first start: `clickclack admin bootstrap` creates the first account
#     (ADMIN_NAME / ADMIN_EMAIL, default Admin / admin@clickclack.local), the
#     workspace and #general, and gives it a random password, saved in
#     /app/data/.icestore-admin-password and shown in the CREDENTIALS box.
#   - Password sign-in is on unless CLICKCLACK_PASSWORD_AUTH_ENABLED=false.
#   - Every blank variable is dropped, so ClickClack uses its default.
#   - ClickClack marks its sign-in cookie Secure, which browsers drop on a
#     plain http address like http://192.168.1.10:8438. So nginx listens on
#     8080 and passes everything to ClickClack on 127.0.0.1:8081; while
#     CLICKCLACK_PUBLIC_URL is not an https address it removes that flag.
# Then the server runs as the unprivileged clickclack user.
set -eu

DATA=${CLICKCLACK_DATA:-/app/data}
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done
export CLICKCLACK_DATA="$DATA"
: "${CLICKCLACK_PASSWORD_AUTH_ENABLED:=true}"
export CLICKCLACK_PASSWORD_AUTH_ENABLED

mkdir -p "$DATA"
chown -R clickclack:clickclack "$DATA"

PW_FILE=$DATA/.icestore-admin-password
email=${ADMIN_EMAIL:-admin@clickclack.local}
if [ ! -s "$PW_FILE" ]; then
  su-exec clickclack clickclack admin bootstrap --name "${ADMIN_NAME:-Admin}" --email "$email" >/dev/null
  pw=$(head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n')
  printf '%s' "$pw" | su-exec clickclack clickclack admin user set-password --email "$email"
  umask 077
  printf '%s' "$pw" > "$PW_FILE"
  printf '%s' "$email" > "$DATA/.icestore-admin-email"
  umask 022
  chown clickclack:clickclack "$PW_FILE" "$DATA/.icestore-admin-email"
  log "first start: created the first account $email with a new password"
fi
[ ! -s "$DATA/.icestore-admin-email" ] || email=$(cat "$DATA/.icestore-admin-email")

# ---- nginx in front (port 8080) ----
export CLICKCLACK_ADDR=127.0.0.1:8081
case ${CLICKCLACK_PUBLIC_URL:-} in
  https://*) cookie="" ;;
  *) cookie="proxy_cookie_flags ~ nosecure;" ;;
esac
mkdir -p /run/nginx
cat > /etc/nginx/nginx.conf <<EOF
worker_processes 1;
error_log /dev/stderr warn;
pid /run/nginx/nginx.pid;
events { worker_connections 1024; }
http {
  access_log off;
  client_max_body_size 0;
  map \$http_upgrade \$connection_upgrade { default upgrade; '' close; }
  server {
    listen 8080;
    location / {
      proxy_pass http://127.0.0.1:8081;
      proxy_http_version 1.1;
      proxy_set_header Host \$http_host;
      proxy_set_header Upgrade \$http_upgrade;
      proxy_set_header Connection \$connection_upgrade;
      proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
      proxy_set_header X-Forwarded-Proto \$scheme;
      proxy_read_timeout 1h;
      proxy_buffering off;
      $cookie
    }
  }
}
EOF
nginx

cred_reset
cred_add URL "http://<your ZimaOS IP>:8438/app"
cred_add EMAIL "$email"
cred_add PASSWORD "$(cat "$PW_FILE")"
cred_note "Change the password in your account settings after the first sign-in."
cred_note "Saved in /DATA/AppData/clickclack/data/.icestore-admin-password"
CRED_DELAY=10 /usr/local/lib/icestore/credentials.sh &

[ "$#" -gt 0 ] || set -- serve
exec su-exec clickclack clickclack "$@"
