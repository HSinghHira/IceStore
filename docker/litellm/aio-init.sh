#!/bin/bash
# First thing that runs in the container. Makes secrets, writes LiteLLM's
# environment, prepares the database, then hands over to supervisord.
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

# The admin UI and the API use relative addresses, so LiteLLM needs no
# public address. PROXY_BASE_URL (README variables) is only for sign-in
# with SSO and links in emails.
ADMIN_PASSWORD_ENV=${ADMIN_PASSWORD:-}

# ---- one folder per stateful service under /data ----
#   /data/postgres   the database (models, virtual keys, teams, spend logs)
#   /data/litellm    optional config.yaml, seen by LiteLLM as /config
STATE=$DATA/state
mkdir -p "$STATE/overrides" "$DATA/postgres" "$DATA/litellm"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

# ---- secrets: made once, kept in /data/state/secrets.env forever ----
# LITELLM_MASTER_KEY is the admin API key. LITELLM_SALT_KEY encrypts the
# provider keys saved in the database: it must never change, or they can't
# be read again. Both can be set in the app settings instead; a value set
# there is used as is.
ensure_secret PG_PASSWORD 16
ensure_secret LITELLM_DB_PASSWORD 16
ensure_secret LITELLM_MASTER_KEY 24 sk-
ensure_secret LITELLM_SALT_KEY 32 sk-
ensure_secret ADMIN_PASSWORD 12
PG_PASSWORD=$(secret PG_PASSWORD)
LITELLM_DB_PASSWORD=$(secret LITELLM_DB_PASSWORD)
MASTER_KEY=${LITELLM_MASTER_KEY:-$(secret LITELLM_MASTER_KEY)}
SALT_KEY=${LITELLM_SALT_KEY:-$(secret LITELLM_SALT_KEY)}
ADMIN_PASSWORD=${ADMIN_PASSWORD_ENV:-$(secret ADMIN_PASSWORD)}
ADMIN_USERNAME=${UI_USERNAME:-admin}

# ---- hostnames from upstream's docker-compose, all pointed at 127.0.0.1 ----
if ! grep -q ' litellm_db' "$HOSTS"; then
  echo "127.0.0.1 db litellm_db litellm" >> "$HOSTS"
fi

# ---- chroot services: the generic part is prep_chroots (lib.sh) ----
chroot_extra() {
  local d=$1 name=$2
  if [ "$(basename "$d")" = litellm ]; then
    # Upstream runs with a read-only root and tmpfs on /tmp and
    # /app/.cache (mode 1777); here they are plain folders anyone may write.
    mkdir -p "$d/tmp" "$d/app/.cache" "$d/config"
    chmod 1777 "$d/tmp" "$d/app/.cache"
    mountpoint -q "$d/config" || mount --bind "$DATA/litellm" "$d/config" 2>/dev/null \
      || log "WARNING: could not bind $DATA/litellm to $d/config; config.yaml will not be read"
  fi
  return 0
}
prep_chroots

# ---- gateway: one port; no service calls a public address from inside ----
EXTRA_LISTEN=""
sed -e "s/@GATEWAY_PORT@/$GATEWAY_PORT/g" -e "s/@EXTRA_LISTEN@/$EXTRA_LISTEN/g" "$NGINX_TPL" > "$NGINX_OUT"

# ---- one env file per service: /run/aio/<service>.env ----
mkdir -p "$RUN"
umask 077
write_env() { local svc=$1; shift; printf '%s\n' "$@" > "$RUN/$svc.env"; }
pass_env() { env | grep -E "^($2)=." >> "$RUN/$1.env" || true; }
TZV="TZ=${TZ:-UTC}"

# From upstream's litellm/deploy/compose/docker-compose.yml: the proxy on
# 4000 with its database, models kept in the database (added in the UI),
# migrations in a writable folder. UI_USERNAME/UI_PASSWORD are the admin
# UI login (upstream's default password would be the master key).
LITELLM_ENV=(
  "$TZV"
  "DATABASE_URL=postgresql://litellm:${LITELLM_DB_PASSWORD}@127.0.0.1:5432/litellm"
  "LITELLM_MASTER_KEY=$MASTER_KEY"
  "LITELLM_SALT_KEY=$SALT_KEY"
  "UI_USERNAME=$ADMIN_USERNAME"
  "UI_PASSWORD=$ADMIN_PASSWORD"
  "STORE_MODEL_IN_DB=${STORE_MODEL_IN_DB:-True}"
  "LITELLM_MIGRATION_DIR=/tmp/litellm-migrations"
  "PORT=4000"
)
if [ -s "$DATA/litellm/config.yaml" ]; then
  LITELLM_ENV+=("CONFIG_FILE_PATH=/config/config.yaml")
  log "using your config.yaml from /DATA/AppData/litellm/data/litellm"
fi
write_env litellm "${LITELLM_ENV[@]}"

# ---- settings: the README variables: list (Apps/litellm/) ----
# LiteLLM reads these itself; blank ones are skipped, so they mean "default".
pass_env litellm 'PROXY_BASE_URL|LITELLM_LOG|LITELLM_MODE|DISABLE_ADMIN_UI|LITELLM_DONT_SHOW_FEEDBACK_BOX|PROXY_BUDGET_RESCHEDULER_(MIN|MAX)_TIME'
pass_env litellm 'OPENAI_API_KEY|OPENAI_API_BASE|ANTHROPIC_API_KEY|GEMINI_API_KEY|GROQ_API_KEY|MISTRAL_API_KEY|DEEPSEEK_API_KEY|OPENROUTER_API_KEY|XAI_API_KEY|COHERE_API_KEY|TOGETHERAI_API_KEY|OLLAMA_API_BASE'
pass_env litellm 'AZURE_API_KEY|AZURE_API_BASE|AZURE_API_VERSION|AWS_ACCESS_KEY_ID|AWS_SECRET_ACCESS_KEY|AWS_REGION_NAME'
pass_env litellm 'SMTP_(HOST|PORT|USERNAME|PASSWORD|SENDER_EMAIL|TLS)'
pass_env litellm 'GOOGLE_CLIENT_ID|GOOGLE_CLIENT_SECRET|MICROSOFT_CLIENT_ID|MICROSOFT_CLIENT_SECRET|MICROSOFT_TENANT|GENERIC_CLIENT_ID|GENERIC_CLIENT_SECRET|GENERIC_AUTHORIZATION_ENDPOINT|GENERIC_TOKEN_ENDPOINT|GENERIC_USERINFO_ENDPOINT'

# Files in /data/state/overrides/<service>.env are appended last, so users can
# change any service setting without rebuilding the image.
for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

# ---- CREDENTIALS banner, printed on every boot once LiteLLM answers ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:7568/ui"
cred_add USERNAME "$ADMIN_USERNAME"
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_add MASTER_KEY "$MASTER_KEY"
cred_note "The master key is the admin API key (Authorization: Bearer <key>). Also saved in /DATA/AppData/litellm/data/state/secrets.env"

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

# ---- built-in data folders and first-start database ----
pg_setup /usr/lib/postgresql/16/bin

if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql \
    -c "CREATE ROLE litellm LOGIN PASSWORD '${LITELLM_DB_PASSWORD}';" \
    -c "CREATE DATABASE litellm OWNER litellm;"
  pg_stop_local
  log "first start: database ready"
fi

exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
