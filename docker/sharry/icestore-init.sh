#!/bin/bash
# IceStore start script for Sharry. Runs as root on every start:
#
#   - /data/secrets.env: the server secret, the admin password and the invite
#     password, made on the first start.
#   - /data/sharry.conf is written on every start from PUBLIC_URL and the
#     SHARRY_* settings.
#   - Every blank variable is dropped, so the app uses its default.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret SERVER_SECRET 32
ensure_secret ADMIN_PASSWORD_MADE 12
ensure_secret INVITE_PASSWORD 12
[ -n "${SERVER_SECRET:-}" ] || SERVER_SECRET=$(secret SERVER_SECRET)
[ -n "$SERVER_SECRET" ] || { log "could not make SERVER_SECRET"; exit 1; }
export SERVER_SECRET
[ -n "${INVITE_PASSWORD:-}" ] || INVITE_PASSWORD=$(secret INVITE_PASSWORD)
[ -n "$INVITE_PASSWORD" ] || { log "could not make INVITE_PASSWORD"; exit 1; }
export INVITE_PASSWORD

# ---- app settings ----
PUBLIC_URL=${PUBLIC_URL:-http://localhost:7779}
SHARRY_ADMIN_PASSWORD=${SHARRY_ADMIN_PASSWORD:-$(secret ADMIN_PASSWORD_MADE)}
case ${SHARRY_SIGNUP_MODE:-invite} in open|invite|closed) MODE=${SHARRY_SIGNUP_MODE:-invite} ;; *) MODE=invite ;; esac
mkdir -p "$DATA/db" "$DATA/files"
cat > "$DATA/sharry.conf" <<CONF
sharry.restserver {
  base-url = "${PUBLIC_URL}"
  bind { address = "0.0.0.0", port = 9090 }
  webapp { default-validity = ${SHARRY_DEFAULT_VALIDITY:-7 days} }
  backend {
    auth {
      server-secret = "hex:${SERVER_SECRET}"
      fixed { enabled = true, user = "admin", password = "${SHARRY_ADMIN_PASSWORD}" }
    }
    jdbc {
      url = "jdbc:h2:///data/db/sharry;MODE=PostgreSQL;DATABASE_TO_LOWER=TRUE;AUTO_SERVER=TRUE"
      user = "sa"
      password = ""
    }
    files {
      default-store = "filesystem"
      stores.filesystem { enabled = true, type = "file-system", directory = "/data/files" }
    }
    signup { mode = "${MODE}", invite-password = "${INVITE_PASSWORD}" }
    share { max-size = "${SHARRY_MAX_SIZE:-1.5G}" }
  }
}
CONF

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

chown -R 10001 "$DATA/db" "$DATA/files" "$DATA/sharry.conf"

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7779")"
cred_add "USER" "admin"
cred_add "PASSWORD" "$SHARRY_ADMIN_PASSWORD"
cred_add "INVITE PASSWORD" "$INVITE_PASSWORD"

/usr/local/lib/icestore/credentials.sh http://127.0.0.1:9090/api/v2/open/info/version &
exec setpriv --reuid=10001 --regid=10001 --clear-groups /opt/sharry/bin/sharry-restserver /data/sharry.conf
