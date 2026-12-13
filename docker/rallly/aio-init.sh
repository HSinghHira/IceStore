#!/bin/bash
# First thing that runs in the container. Makes secrets, writes each
# service's environment, prepares the database, then hands over to
# supervisord.
set -euo pipefail

DATA=${AIO_DATA:-/data}
ROOTFS=${AIO_ROOTFS:-/opt/rootfs}
META=${AIO_META:-/opt/meta}
RUN=${AIO_RUN:-/run/aio}
HOSTS=${AIO_HOSTS:-/etc/hosts}
NGINX_TPL=${AIO_NGINX_TPL:-/etc/nginx/aio.conf.tpl}
NGINX_OUT=${AIO_NGINX_OUT:-/etc/nginx/aio.conf}
GATEWAY_PORT=8080

# Shared IceStore helpers (docker/_common/lib.sh): log, ensure_secret, secret,
# cred_add, prep_chroots, pg_*.
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

# ---- public address: Rallly's NEXT_PUBLIC_BASE_URL ----
# Sign-in (next-auth) and every link in emails use this address, and sign-in
# sends the browser back to it, so it must be the address people type.
PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:7151}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL is still $PUBLIC_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings"
    PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
hostport=${PUBLIC_URL#*://}
hostport=${hostport%%/*}
host=${hostport%%:*}
log "Rallly works at $PUBLIC_URL (open it at exactly that address)"

# ---- one folder per stateful service under /data ----
# Polls, people and settings are all in the database.
STATE=$DATA/state
mkdir -p "$STATE/overrides" "$DATA/postgres"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

# ---- secrets: made once, kept in /data/state/secrets.env forever ----
# PG_PASSWORD: postgres superuser. RALLLY_DB_PASSWORD: the "rallly" role.
# SECRET_PASSWORD encrypts sessions (at least 32 characters). MAIL_PASSWORD
# is the /mail viewer login.
ensure_secret PG_PASSWORD 16
ensure_secret RALLLY_DB_PASSWORD 16
ensure_secret SECRET_PASSWORD 32
ensure_secret MAIL_PASSWORD 12
PG_PASSWORD=$(secret PG_PASSWORD)
RALLLY_DB_PASSWORD=$(secret RALLLY_DB_PASSWORD)
MAIL_PASSWORD=$(secret MAIL_PASSWORD)
APP_SECRET=$(secret SECRET_PASSWORD)

# ---- email: blank SMTP_HOST = the built-in mail viewer at /mail ----
SMTP_HOST_SET=${SMTP_HOST:-}
if [ -z "$SMTP_HOST_SET" ]; then
  log "no SMTP_HOST set: sign-in codes and other emails go to the mail viewer at $PUBLIC_URL/mail/"
fi

# Mail viewer (/mail) login. It shows sign-in codes, so it is never open:
# blank MP_UI_AUTH = user "admin" with a password made on first start, kept
# in the data folder. A value you set wins.
MAIL_LOGIN_FILE=$DATA/mail-password.txt
MAIL_UI_AUTH=${MP_UI_AUTH:-}
if [ -z "$MAIL_UI_AUTH" ]; then
  MAIL_UI_AUTH="admin:$MAIL_PASSWORD"
  if [ ! -s "$MAIL_LOGIN_FILE" ]; then
    printf 'Mail viewer (/mail) login\nusername: admin\npassword: %s\n' "$MAIL_PASSWORD" > "$MAIL_LOGIN_FILE"
    chmod 600 "$MAIL_LOGIN_FILE"
  fi
fi

# ---- CREDENTIALS banner, printed on every boot once the app answers ----
SHOW_URL=$(cred_url "$PUBLIC_URL")
cred_reset
cred_add URL "$SHOW_URL"
if [ -z "$SMTP_HOST_SET" ]; then
  if [ -n "${MP_UI_AUTH:-}" ]; then
    cred_add "MAIL VIEWER" "$SHOW_URL/mail  ${MP_UI_AUTH%%:*} / ${MP_UI_AUTH#*:}"
  else
    cred_add "MAIL VIEWER" "$SHOW_URL/mail  admin / $MAIL_PASSWORD"
    cred_note "Mail viewer login also saved in $MAIL_LOGIN_FILE"
  fi
  cred_note "Sign in with any email address; the sign-in code lands in the mail viewer."
else
  cred_note "Sign in with your email address; the sign-in code is sent by your SMTP server."
fi
if [ -n "${INITIAL_ADMIN_EMAIL:-}" ] && [ "${INITIAL_ADMIN_EMAIL}" != "CHANGEME@example.com" ]; then
  cred_note "Admin: sign in as ${INITIAL_ADMIN_EMAIL}, then open $SHOW_URL/control-panel and claim admin rights."
fi

# ---- hostnames from upstream's docker-compose, all pointed at 127.0.0.1 ----
if ! grep -q 'rallly_db' "$HOSTS"; then
  echo "127.0.0.1 rallly_db rallly_selfhosted rallly-mailpit" >> "$HOSTS"
fi

# ---- chroot services: the generic part is prep_chroots (lib.sh) ----
chroot_extra() {
  # Rallly and Mailpit keep nothing in their own filesystems: no extra mounts.
  return 0
}
prep_chroots

# ---- gateway: also listen on the PUBLIC_URL port, so services that call
# ---- PUBLIC_URL from inside the container reach the gateway ----
PUBLIC_PORT=""
[[ $hostport == *:* ]] && PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 1025 3000 5432 8025 "
if [[ $PUBLIC_PORT =~ ^[0-9]+$ ]] && [ "$PUBLIC_PORT" != "$GATEWAY_PORT" ]; then
  case "$INTERNAL_PORTS" in
    *" $PUBLIC_PORT "*) log "PUBLIC_URL port $PUBLIC_PORT is used inside the container; internal calls to $PUBLIC_URL may fail" ;;
    *) EXTRA_LISTEN="listen $PUBLIC_PORT;"
       log "also listening on $PUBLIC_PORT inside the container so services can reach $PUBLIC_URL" ;;
  esac
fi

# Host is localhost (PUBLIC_URL not set yet): anyone on another address gets
# a note saying what to set, not a sign-in that sends them to localhost.
GUARD_FILE=$(dirname "$NGINX_OUT")/aio-guard.conf
case $host in
  localhost|127.0.0.1)
    cat > "$GUARD_FILE" <<'EOF'
if ($host !~* "^(localhost|127\.0\.0\.1)$") {
    return 503 "Rallly is not set up for this address yet.\n\nPUBLIC_URL still has no ZimaOS IP in it, so sign-in would send you to localhost.\n\nOpen the Rallly app settings in ZimaOS, set PUBLIC_URL to http://$host:7151 and save. Rallly restarts and then works at that address.\n";
}
EOF
    ;;
  *) : > "$GUARD_FILE" ;;
esac
sed_escape() { printf '%s' "$1" | sed -e 's/[\/&]/\\&/g'; }
sed -e "s/@GATEWAY_PORT@/$GATEWAY_PORT/g" -e "s/@EXTRA_LISTEN@/$EXTRA_LISTEN/g" \
    -e "s/@GUARD_FILE@/$(sed_escape "$GUARD_FILE")/g" \
    "$NGINX_TPL" > "$NGINX_OUT"

# ---- one env file per service: /run/aio/<service>.env ----
mkdir -p "$RUN"
umask 077
write_env() { local svc=$1; shift; printf '%s\n' "$@" > "$RUN/$svc.env"; }
pass_env() { env | grep -E "^($2)=." >> "$RUN/$1.env" || true; }
TZV="TZ=${TZ:-UTC}"

# Email: the built-in mail viewer needs no login or TLS; a real server gets
# port 587 unless you set another.
if [ -z "$SMTP_HOST_SET" ]; then
  SMTP=("SMTP_HOST=127.0.0.1" "SMTP_PORT=1025" "SMTP_SECURE=false")
else
  SMTP=("SMTP_HOST=$SMTP_HOST_SET" "SMTP_PORT=${SMTP_PORT:-587}" "SMTP_SECURE=${SMTP_SECURE:-false}")
fi

# From upstream's docker-compose.yml and the self-hosting configuration docs,
# with the database on 127.0.0.1 and every secret made above. Image uploads
# need S3 storage (README variables); without it Rallly turns them off.
write_env rallly "$TZV" \
  "NODE_ENV=production" \
  "PORT=3000" \
  "HOSTNAME=0.0.0.0" \
  "DATABASE_URL=postgres://rallly:$RALLLY_DB_PASSWORD@127.0.0.1:5432/rallly" \
  "SECRET_PASSWORD=$APP_SECRET" \
  "NEXT_PUBLIC_BASE_URL=$PUBLIC_URL" \
  "SUPPORT_EMAIL=${SUPPORT_EMAIL:-support@rallly.local}" \
  "EMAIL_PROVIDER=smtp" \
  "${SMTP[@]}"

# ---- settings: the README variables: list (Apps/rallly/) ----
# Rallly reads these itself on every start; blank ones are skipped, so they
# mean "default". With the mail viewer, the SMTP login and TLS settings are
# skipped: it needs none of them.
if [ -n "$SMTP_HOST_SET" ]; then
  pass_env rallly 'SMTP_(USER|PWD|REJECT_UNAUTHORIZED|TLS_SERVERNAME)'
fi
pass_env rallly 'NOREPLY_EMAIL|NOREPLY_EMAIL_NAME|INITIAL_ADMIN_EMAIL'
pass_env rallly 'EMAIL_LOGIN_ENABLED|REGISTRATION_ENABLED|ALLOWED_EMAILS'
pass_env rallly 'OIDC_[A-Z_]+|GOOGLE_(CLIENT_ID|CLIENT_SECRET|LOGIN_ENABLED)|MICROSOFT_(TENANT_ID|CLIENT_ID|CLIENT_SECRET|LOGIN_ENABLED)'
pass_env rallly 'CONFERENCING_PROVIDERS|ZOOM_(CLIENT_ID|CLIENT_SECRET|WEBHOOK_SECRET_TOKEN)|WEBEX_(CLIENT_ID|CLIENT_SECRET)'
pass_env rallly 'S3_(BUCKET_NAME|ENDPOINT|ACCESS_KEY_ID|SECRET_ACCESS_KEY|REGION)'
pass_env rallly 'RATE_LIMIT_ENABLED|TRUSTED_PROXIES'

write_env mailpit "$TZV" \
  "MP_SMTP_AUTH_ACCEPT_ANY=1" \
  "MP_SMTP_AUTH_ALLOW_INSECURE=1" \
  "MP_SMTP_BIND_ADDR=127.0.0.1:1025" \
  "MP_UI_BIND_ADDR=127.0.0.1:8025" \
  "MP_WEBROOT=/mail/" \
  "MP_UI_AUTH=$MAIL_UI_AUTH"
pass_env mailpit 'MP_MAX_MESSAGES'

# Files in /data/state/overrides/<service>.env are appended last, so users can
# change any service setting without rebuilding the image.
for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

# ---- built-in data folders and first-start database ----
pg_setup /usr/lib/postgresql/18/bin

if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums

  # Upstream's compose connects as the Postgres superuser, so the "rallly"
  # role is one too and the Prisma migrations behave the same.
  pg_start_local
  pg_psql \
    -c "CREATE ROLE rallly LOGIN SUPERUSER PASSWORD '${RALLLY_DB_PASSWORD}';" \
    -c "CREATE DATABASE rallly OWNER rallly;"
  pg_stop_local
  log "first start: database ready"
fi

exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
