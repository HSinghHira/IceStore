#!/bin/bash
# IceStore start script for Zulip. Runs as root on every start, then hands
# over to upstream's /sbin/entrypoint.sh:
#
#   - /data/zulip-secrets.conf: upstream's secrets file (upstream keeps it
#     in /data too). The passwords for RabbitMQ, Redis and memcached are
#     put in it on first start, so the services here can be set up with
#     them (and a postgres_password, which upstream's start-up reads although
#     the database here uses peer sign-in); generate_secrets adds the rest.
#   - PostgreSQL 16 in /data/postgresql (database and role "zulip", with
#     Zulip's own schema), RabbitMQ in /data/rabbitmq; Redis and memcached
#     keep nothing on disk, as upstream runs them.
#   - The four services are started here for upstream's migrations; the
#     supervisord shim stops them and supervisord runs them from then on.
#   - PUBLIC_URL becomes Zulip's EXTERNAL_HOST and EXTERNAL_URI_SCHEME. Zulip only answers on that
#     host name, so it must be the address you open it at; while it still
#     has [ZIMAOS-IP-ADDRESS], localhost is used and the log says so.
#   - Zulip has no default account: while no organization exists, a link
#     to create one (and its owner account) is put in the CREDENTIALS box.
set -euo pipefail

DATA=/data
PORT=7535
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
PGBIN=/usr/lib/postgresql/16/bin
SECRETS=$DATA/zulip-secrets.conf

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:$PORT}
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL is still $PUBLIC_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:$PORT. Zulip only answers on that address."
    PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
HOSTPORT=${PUBLIC_URL#*://}; HOSTPORT=${HOSTPORT%%/*}
export SETTING_EXTERNAL_HOST=${SETTING_EXTERNAL_HOST:-$HOSTPORT}
case $PUBLIC_URL in
  https://*) export SETTING_EXTERNAL_URI_SCHEME=https:// ;;
  *) export SETTING_EXTERNAL_URI_SCHEME=http:// ;;
esac
# Zulip names its bots with addresses on the server's host name; an IP
# address is not a valid email domain, so give them one.
case ${HOSTPORT%%:*} in
  localhost|*[!0-9.]*) : ;;
  *) export SETTING_FAKE_EMAIL_DOMAIN=${SETTING_FAKE_EMAIL_DOMAIN:-zulip.home.arpa} ;;
esac
export SETTING_ZULIP_ADMINISTRATOR=${SETTING_ZULIP_ADMINISTRATOR:-admin@example.com}
export SETTING_REMOTE_POSTGRES_HOST=/var/run/postgresql
export SETTING_RABBITMQ_HOST=127.0.0.1 SETTING_REDIS_HOST=127.0.0.1 SETTING_MEMCACHED_LOCATION=127.0.0.1:11211

# ---- secrets for the services here ----
mkdir -p "$DATA"
[ -s "$SECRETS" ] || printf '[secrets]\n' > "$SECRETS"
chmod 640 "$SECRETS"
for k in rabbitmq_password redis_password memcached_password postgres_password; do
  crudini --get "$SECRETS" secrets "$k" >/dev/null 2>&1 || crudini --set "$SECRETS" secrets "$k" "$(openssl rand -hex 24)"
done
chown zulip:zulip "$SECRETS"
RABBIT_PW=$(crudini --get "$SECRETS" secrets rabbitmq_password)
REDIS_PW=$(crudini --get "$SECRETS" secrets redis_password)
MEMC_PW=$(crudini --get "$SECRETS" secrets memcached_password)

# Redis: password, no persistence (as upstream's redis container).
printf 'bind 127.0.0.1\nport 6379\ndir /var/lib/redis\nsave ""\nappendonly no\nrequirepass %s\n' "$REDIS_PW" > /etc/redis/icestore.conf
mkdir -p /var/lib/redis && chown redis:redis /var/lib/redis
chown redis:redis /etc/redis/icestore.conf; chmod 600 /etc/redis/icestore.conf
# memcached: SASL user zulip@localhost, as Zulip's own puppet sets it up.
mkdir -p /etc/sasl2
printf 'mech_list: plain\nsasldb_path: /etc/sasl2/memcached-sasldb2\n' > /etc/sasl2/memcached.conf
printf '%s' "$MEMC_PW" | saslpasswd2 -p -a memcached -c -f /etc/sasl2/memcached-sasldb2 zulip@localhost
chown memcache /etc/sasl2/memcached-sasldb2; chmod 600 /etc/sasl2/memcached-sasldb2

# ---- PostgreSQL ----
mkdir -p /var/run/postgresql "$DATA/postgresql" "$DATA/rabbitmq"
chown postgres:postgres /var/run/postgresql "$DATA/postgresql"
chmod 700 "$DATA/postgresql"
chown -R rabbitmq:rabbitmq "$DATA/rabbitmq"
NEW_DB=
if [ ! -s "$DATA/postgresql/PG_VERSION" ]; then
  log "first start: creating the database"
  setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/initdb" -D "$DATA/postgresql" -E UTF8 --locale=C.UTF-8 --auth-local=peer --auth-host=scram-sha-256 >/dev/null
  NEW_DB=1
fi

/usr/local/bin/zulip-svc start-all

if [ -n "$NEW_DB" ]; then
  setpriv --reuid=postgres --regid=postgres --init-groups psql -q -h /var/run/postgresql <<'SQL'
CREATE USER zulip;
CREATE DATABASE zulip OWNER zulip ENCODING 'UTF8' TEMPLATE template0;
\c zulip
CREATE SCHEMA zulip AUTHORIZATION zulip;
ALTER ROLE zulip SET search_path TO zulip,public;
SQL
fi

# RabbitMQ user for Zulip's queues.
R() { setpriv --reuid=rabbitmq --regid=rabbitmq --init-groups env HOME=/var/lib/rabbitmq \
  RABBITMQ_MNESIA_BASE=/data/rabbitmq/mnesia RABBITMQ_NODENAME=rabbit@localhost rabbitmqctl -q "$@"; }
R add_user zulip "$RABBIT_PW" >/dev/null 2>&1 || R change_password zulip "$RABBIT_PW" >/dev/null
R set_user_tags zulip administrator >/dev/null
R set_permissions -p / zulip '.*' '.*' '.*' >/dev/null
R delete_user guest >/dev/null 2>&1 || true

# ---- the organization link, once Zulip answers ----
(
  for _ in $(seq 300); do curl -fs -o /dev/null http://127.0.0.1/health && break; sleep 5; done
  M=/home/zulip/deployments/current/manage.py
  REALMS=$(su zulip -c "$M shell -c 'from zerver.models import Realm; print(Realm.objects.exclude(string_id=\"zulipinternal\").count())'" 2>/dev/null | tail -1)
  if [ "$REALMS" = 0 ]; then
    LINK=$(su zulip -c "$M generate_realm_creation_link" 2>/dev/null | sed 's/\x1b\[[0-9;]*m//g' | grep -o 'http[^ ]*' | tail -1)
    cred_reset
    cred_add "CREATE YOUR ORGANIZATION" "$LINK"
    cred_note "Open this link to make your Zulip organization and its owner account. It works once; restart the app for a new one."
    /usr/local/lib/icestore/credentials.sh http://127.0.0.1/health
  fi
) &

exec /sbin/entrypoint.sh "$@"
