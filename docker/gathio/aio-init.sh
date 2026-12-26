#!/bin/bash
# First thing that runs in the container. Writes Gathio's config.toml from the
# app settings, sets up the chroots, then hands over to supervisord.
set -euo pipefail

DATA=${AIO_DATA:-/data}
ROOTFS=${AIO_ROOTFS:-/opt/rootfs}
META=${AIO_META:-/opt/meta}
RUN=${AIO_RUN:-/run/aio}
HOSTS=${AIO_HOSTS:-/etc/hosts}
NGINX_TPL=${AIO_NGINX_TPL:-/etc/nginx/aio.conf.tpl}
NGINX_OUT=${AIO_NGINX_OUT:-/etc/nginx/aio.conf}
GATEWAY_PORT=8080

. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

# ---- public address: used in the links Gathio shows and emails ----
PUBLIC_URL=${PUBLIC_URL:-http://localhost:7480}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
hostport=${PUBLIC_URL#*://}
hostport=${hostport%%/*}

# ---- folders under /data ----
STATE=$DATA/state
mkdir -p "$STATE/overrides" "$DATA/mongo" "$DATA/images" "$DATA/static"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

if ! grep -q ' mongo$' "$HOSTS"; then echo "127.0.0.1 mongo" >> "$HOSTS"; fi

# MongoDB keeps /data/db, Gathio its uploaded event images and static pages,
# all bound from /data.
bind_dir() {
  mkdir -p "$2"
  mountpoint -q "$2" || mount --bind "$1" "$2" 2>/dev/null \
    || log "WARNING: could not bind $1 to $2; it will not survive an update"
}
chroot_extra() {
  local d=$1 name=$2
  case $name in
    mongo)  bind_dir "$DATA/mongo" "$d/data/db" ;;
    gathio)
      bind_dir "$DATA/images" "$d/app/public/events"
      if [ -z "$(ls -A "$DATA/static" 2>/dev/null)" ] && [ -d "$d/app/static" ]; then
        cp -a "$d/app/static/." "$DATA/static/" 2>/dev/null || true
      fi
      bind_dir "$DATA/static" "$d/app/static"
      ;;
  esac
  return 0
}
prep_chroots

# ---- Gathio's config.toml, written on every start from the settings ----
toml() { local v=${1//\\/\\\\}; printf '"%s"' "${v//\"/\\\"}"; }
bool() { case "${1,,}" in true|1|yes|on) echo true ;; *) echo false ;; esac; }
emails=""
if [ -n "${GATHIO_CREATOR_EMAILS:-}" ]; then
  IFS=',' read -ra list <<< "$GATHIO_CREATOR_EMAILS"
  for e in "${list[@]}"; do e=$(echo "$e" | xargs); [ -n "$e" ] && emails+="$(toml "$e"), "; done
  emails=${emails%, }
fi
conf=$ROOTFS/gathio/app/config/config.toml
mkdir -p "$(dirname "$conf")"
cat > "$conf" <<TOML
# Written by IceStore's aio-init on every start. Change the app settings instead.
[general]
domain = $(toml "$hostport")
port = "3000"
email = $(toml "${GATHIO_EMAIL:-contact@example.com}")
site_name = $(toml "${GATHIO_SITE_NAME:-Gathio}")
is_federated = $(bool "${GATHIO_FEDERATED:-false}")
delete_after_days = ${GATHIO_DELETE_AFTER_DAYS:-7}
email_logo_url = $(toml "${GATHIO_EMAIL_LOGO_URL:-}")
show_kofi = false
show_public_event_list = $(bool "${GATHIO_SHOW_PUBLIC_EVENTS:-false}")
max_comment_length = ${GATHIO_MAX_COMMENT_LENGTH:-5000}
allow_comments_after_event_default = true
mail_service = $(toml "${GATHIO_MAIL_SERVICE:-none}")
creator_email_addresses = [${emails}]

[database]
mongodb_url = "mongodb://127.0.0.1:27017/gathio"

[nodemailer]
smtp_server = $(toml "${SMTP_SERVER:-}")
smtp_port = $(toml "${SMTP_PORT:-}")
smtp_username = $(toml "${SMTP_USERNAME:-}")
smtp_password = $(toml "${SMTP_PASSWORD:-}")

[sendgrid]
api_key = $(toml "${SENDGRID_API_KEY:-}")

[mailgun]
domain = $(toml "${MAILGUN_DOMAIN:-}")
api_key = $(toml "${MAILGUN_API_KEY:-}")
api_url = $(toml "${MAILGUN_API_URL:-https://api.mailgun.net}")
TOML
chmod 644 "$conf"

sed -e "s/@GATEWAY_PORT@/$GATEWAY_PORT/g" -e "s/@EXTRA_LISTEN@//g" "$NGINX_TPL" > "$NGINX_OUT"

# ---- one env file per service: /run/aio/<service>.env ----
mkdir -p "$RUN"
umask 077
write_env() { local svc=$1; shift; printf '%s\n' "$@" > "$RUN/$svc.env"; }
TZV="TZ=${TZ:-UTC}"
write_env mongo "$TZV"
write_env gathio "$TZV" "NODE_ENV=production"

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

# ---- CREDENTIALS banner ----
cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "No account is needed: anyone who opens the app can make an event. Keep each event's edit link; set GATHIO_CREATOR_EMAILS to limit who can make events."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
