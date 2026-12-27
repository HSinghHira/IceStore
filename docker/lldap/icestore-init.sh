#!/bin/sh
# IceStore start script for LLDAP (the image's entrypoint; runs as root):
#
#   - LLDAP_JWT_SECRET, LLDAP_KEY_SEED and LLDAP_LDAP_USER_PASS set in the
#     app settings win; blank means the ones in /data/.icestore-secrets.env,
#     made on first start. Upstream's template ships a fixed key seed, so
#     every install gets its own here. Never change the key seed afterwards:
#     the stored passwords depend on it.
#   - listens on 0.0.0.0, so it also starts on hosts without IPv6
#   - then upstream's /docker-entrypoint.sh runs (it drops to UID:GID)
set -eu

SECRETS=/data/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

rnd() { head -c "$1" /dev/urandom | od -An -tx1 | tr -d ' \n'; }

mkdir -p /data
umask 077
touch "$SECRETS"
for n in JWT_SECRET:32 KEY_SEED:32 ADMIN_PASSWORD:12; do
  name=${n%%:*}
  grep -q "^$name=" "$SECRETS" || { echo "$name=$(rnd "${n##*:}")" >> "$SECRETS"; log "made $name"; }
done
umask 022
[ -n "${LLDAP_JWT_SECRET:-}" ] || LLDAP_JWT_SECRET=$(secret JWT_SECRET)
[ -n "${LLDAP_KEY_SEED:-}" ] || LLDAP_KEY_SEED=$(secret KEY_SEED)
[ -n "${LLDAP_LDAP_USER_PASS:-}" ] || LLDAP_LDAP_USER_PASS=$(secret ADMIN_PASSWORD)
export LLDAP_JWT_SECRET LLDAP_KEY_SEED LLDAP_LDAP_USER_PASS
export LLDAP_HTTP_HOST="${LLDAP_HTTP_HOST:-0.0.0.0}"
export LLDAP_LDAP_HOST="${LLDAP_LDAP_HOST:-0.0.0.0}"
export LLDAP_LDAP_BASE_DN="${LLDAP_LDAP_BASE_DN:-dc=example,dc=com}"
export LLDAP_LDAP_USER_DN="${LLDAP_LDAP_USER_DN:-admin}"
chown "${UID:-1000}:${GID:-1000}" "$SECRETS"

cred_reset
cred_add URL "http://<your ZimaOS IP>:8109"
cred_add USERNAME "$LLDAP_LDAP_USER_DN"
cred_add PASSWORD "$LLDAP_LDAP_USER_PASS"
cred_add "BASE DN" "$LLDAP_LDAP_BASE_DN"
cred_add "LDAP" "ldap://<your ZimaOS IP>:8110"
cred_note "This is the admin password from the first start. If you changed it in LLDAP, use yours."
cred_note "Also saved in /DATA/AppData/lldap/data/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:17170/health &

exec tini -- /docker-entrypoint.sh run --config-file /data/lldap_config.toml "$@"
