#!/bin/bash
# IceStore start script for Coolify. Runs as root, once per start, then hands
# over to upstream's own entrypoint and s6 as www-data (PID 1, like upstream).
#
#   /data/icestore      this app's own state:
#     secrets.env       APP_ID, APP_KEY, database / Redis / realtime keys,
#                       made on first start (what Coolify's installer makes)
#     postgres/ redis/  Coolify's database and queue
#     ssh/              this container's SSH host keys
#   /data/coolify       Coolify's own folder, laid out as the host installer
#                       makes it: source/.env, ssh/keys, applications, proxy...
#   /var/lib/docker     the Docker engine inside this app: your deployed apps,
#                       their images and volumes, Coolify's Traefik proxy
#
# Coolify manages its "localhost" server over SSH as root@host.docker.internal.
# Here that name points at 127.0.0.1, where sshd (127.0.0.1 only, key only)
# gives it this container, whose Docker engine is the inner one above.
#
# Variables from the app settings (blank = upstream default):
#   ROOT_USERNAME ROOT_USER_EMAIL ROOT_USER_PASSWORD   first admin (both of
#       email and password, or the first person to open Coolify makes it)
#   DOCKER_BIP DOCKER_ADDRESS_POOL_BASE DOCKER_ADDRESS_POOL_SIZE
#   DOCKER_STORAGE_DRIVER                              inner Docker engine
#   PUSHER_HOST PUSHER_PORT TERMINAL_HOST TERMINAL_PORT TERMINAL_PROTOCOL
#       browser WebSocket address (blank = the address the browser is on)
#   PHP_MEMORY_LIMIT                                   read by upstream
set -euo pipefail

DATA=/data/icestore
CF=/data/coolify
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

# ---- cgroup v2: let the inner Docker make its own cgroups (as docker:dind) ----
# Move every process (only this script so far) into a child group, then turn
# on all controllers for the children. Needs a private cgroup namespace, the
# Docker default on cgroup v2.
if [ -f /sys/fs/cgroup/cgroup.controllers ] && [ -z "${AIO_DRY_RUN:-}" ]; then
  mkdir -p /sys/fs/cgroup/init
  xargs -rn1 < /sys/fs/cgroup/cgroup.procs > /sys/fs/cgroup/init/cgroup.procs 2>/dev/null || :
  sed -e 's/ / +/g' -e 's/^/+/' < /sys/fs/cgroup/cgroup.controllers \
    > /sys/fs/cgroup/cgroup.subtree_control 2>/dev/null || \
    log "warning: could not turn on cgroup controllers for the inner Docker"
fi

mkdir -p "$DATA/postgres" "$DATA/redis" "$DATA/ssh" /run/icestore
chmod 755 /run/icestore
umask 077
touch "$SECRETS"

# ---- secrets (Coolify's installer makes the same ones) ----
# A key missing from secrets.env is taken back from the .env this script wrote
# last time (/data/coolify/source/.env), so a lost secrets.env loses nothing.
OLD_ENV=$CF/source/.env
for k in APP_ID APP_KEY DB_PASSWORD REDIS_PASSWORD PUSHER_APP_ID PUSHER_APP_KEY PUSHER_APP_SECRET; do
  grep -q "^$k=" "$SECRETS" && continue
  old=$(sed -n "s/^$k=//p" "$OLD_ENV" 2>/dev/null | head -n 1 || true)
  if [ -n "$old" ]; then
    echo "$k=$old" >> "$SECRETS"
    log "took $k back from /data/coolify/source/.env into secrets.env."
  fi
done
ensure_secret APP_ID 16
if ! grep -q '^APP_KEY=' "$SECRETS"; then
  # Coolify encrypts keys and passwords in its database with APP_KEY. A new
  # one for an existing database would make them unreadable: stop instead.
  if [ -s "$DATA/postgres/PG_VERSION" ]; then
    log "APP_KEY is missing from /data/icestore/secrets.env and /data/coolify/source/.env, but Coolify's database already exists."
    log "Put the old APP_KEY=... line back into /data/icestore/secrets.env (from a backup) and start the app again."
    exit 1
  fi
  echo "APP_KEY=base64:$(openssl rand -base64 32 | tr -d '\n')" >> "$SECRETS"
  log "first start: made this install's own keys in /data/icestore/secrets.env."
fi
ensure_secret DB_PASSWORD 24
ensure_secret REDIS_PASSWORD 24
ensure_secret PUSHER_APP_ID 32
ensure_secret PUSHER_APP_KEY 32
ensure_secret PUSHER_APP_SECRET 32
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
REDIS_PASSWORD=$(secret REDIS_PASSWORD)
export DB_PASSWORD REDIS_PASSWORD

umask 022

# ---- every blank variable: the default (ZimaOS passes empty strings) ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

# ---- /data/coolify, as the host installer lays it out ----
# New folders get the installer's owner and mode (9999:root, 700); folders
# that already exist are left as they are, as the installer does.
for d in "" applications databases backups services proxy proxy/dynamic sentinel; do
  if [ ! -d "$CF/$d" ]; then
    mkdir -p "$CF/$d"
    chown 9999:root "$CF/$d"
    chmod 700 "$CF/$d"
  fi
done
mkdir -p "$CF/source" "$CF/images" "$CF/ssh/keys" "$CF/ssh/mux"
ENV_FILE=$CF/source/.env
{
  echo "# Written by IceStore on every start from /data/icestore/secrets.env."
  echo "# Edits here are lost; use the app settings in ZimaOS instead."
  echo "APP_NAME=Coolify"
  echo "APP_ENV=production"
  echo "DB_USERNAME=coolify"
  echo "DB_DATABASE=coolify"
  echo "DB_HOST=127.0.0.1"
  echo "REDIS_HOST=127.0.0.1"
  echo "AUTOUPDATE=false"
  echo "PUSHER_BACKEND_PORT=6001"
  echo "REGISTRY_URL=docker.io"
  for k in APP_ID APP_KEY DB_PASSWORD REDIS_PASSWORD PUSHER_APP_ID PUSHER_APP_KEY PUSHER_APP_SECRET; do
    echo "$k=$(secret "$k")"
  done
  # Optional settings people add in the app settings.
  for k in ROOT_USERNAME ROOT_USER_EMAIL ROOT_USER_PASSWORD \
           PUSHER_HOST PUSHER_PORT TERMINAL_HOST TERMINAL_PORT TERMINAL_PROTOCOL; do
    [ -z "${!k:-}" ] || printf "%s='%s'\n" "$k" "${!k//\'/\'\\\'\'}"
  done
} > "$ENV_FILE.tmp"
mv "$ENV_FILE.tmp" "$ENV_FILE"
chown 9999:root "$CF"
chown -R 9999:root "$CF/source" "$CF/ssh" "$CF/images"
chmod -R u+rwX,go-rwx "$CF/source" "$CF/ssh" "$CF/images"

# ---- SSH: Coolify's key for localhost, and sshd on 127.0.0.1 ----
KEY=$CF/ssh/keys/id.root@host.docker.internal
if [ ! -s "$KEY" ]; then
  ssh-keygen -t ed25519 -a 100 -f "$KEY" -q -N "" -C coolify
  rm -f "$KEY.pub"
  log "first start: made Coolify's SSH key for localhost."
fi
chown 9999:root "$KEY"
chmod 600 "$KEY"
mkdir -p /root/.ssh
chmod 700 /root/.ssh
ssh-keygen -y -f "$KEY" | sed 's/$/ coolify/' > /root/.ssh/authorized_keys
chmod 600 /root/.ssh/authorized_keys
for t in ed25519 rsa ecdsa; do
  [ -s "$DATA/ssh/ssh_host_${t}_key" ] || ssh-keygen -t "$t" -f "$DATA/ssh/ssh_host_${t}_key" -q -N ""
done
# A locked root (password "!") can't sign in even with a key.
sed -i 's/^root:![^:]*:/root:*:/' /etc/shadow
cat > /etc/ssh/sshd_config <<EOF
ListenAddress 127.0.0.1
Port 22
HostKey $DATA/ssh/ssh_host_ed25519_key
HostKey $DATA/ssh/ssh_host_rsa_key
HostKey $DATA/ssh/ssh_host_ecdsa_key
PermitRootLogin prohibit-password
PasswordAuthentication no
KbdInteractiveAuthentication no
AuthorizedKeysFile .ssh/authorized_keys
MaxSessions 100
MaxStartups 100:30:200
ClientAliveInterval 30
Subsystem sftp internal-sftp
EOF

# host.docker.internal is this container (Coolify's localhost server).
hosts=$(grep -v 'host\.docker\.internal' /etc/hosts || true)
printf '%s\n127.0.0.1\thost.docker.internal\n' "$hosts" > /etc/hosts 2>/dev/null || \
  log "warning: could not add host.docker.internal to /etc/hosts"

# ---- inner Docker engine ----
# Its own address ranges, away from ZimaOS's Docker (172.17.x and up). Each
# value is checked; one that doesn't fit falls back to the default.
CIDR_RE='^([0-9]{1,3}\.){3}[0-9]{1,3}/[0-9]{1,2}$'
pick() {  # pick NAME VALUE DEFAULT REGEX
  if [ -z "$2" ]; then printf '%s' "$3"
  elif [[ $2 =~ $4 ]]; then printf '%s' "$2"
  else log "ignoring $1=$2: not a valid value, using $3" >&2; printf '%s' "$3"
  fi
}
BIP=$(pick DOCKER_BIP "${DOCKER_BIP:-}" 10.210.0.1/24 "$CIDR_RE")
POOL=$(pick DOCKER_ADDRESS_POOL_BASE "${DOCKER_ADDRESS_POOL_BASE:-}" 10.211.0.0/16 "$CIDR_RE")
POOL_SIZE=$(pick DOCKER_ADDRESS_POOL_SIZE "${DOCKER_ADDRESS_POOL_SIZE:-}" 24 '^[0-9]{1,2}$')
STORAGE=$(pick DOCKER_STORAGE_DRIVER "${DOCKER_STORAGE_DRIVER:-}" "" '^[a-z0-9-]+$')
mkdir -p /etc/docker /var/lib/docker
{
  echo "{"
  echo "  \"bip\": \"$BIP\","
  echo "  \"default-address-pools\": [{\"base\": \"$POOL\", \"size\": $POOL_SIZE}],"
  [ -z "$STORAGE" ] || echo "  \"storage-driver\": \"$STORAGE\","
  echo "  \"log-driver\": \"json-file\","
  echo "  \"log-opts\": {\"max-size\": \"10m\", \"max-file\": \"3\"}"
  echo "}"
} > /etc/docker/daemon.json
chmod 644 /etc/docker/daemon.json

# ---- PostgreSQL ----
pg_setup /usr/libexec/postgresql18 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE coolify LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE coolify OWNER coolify;"
  pg_stop_local
fi
# (If a first start stopped half way, the role and database are made below,
# once PostgreSQL runs.)

# ---- Redis ----
id redis >/dev/null
chown -R redis:redis "$DATA/redis"
cat > /run/icestore/redis.conf <<EOF
bind 127.0.0.1
port 6379
dir $DATA/redis
save 20 1
appendonly no
loglevel warning
requirepass $REDIS_PASSWORD
EOF
chown redis:redis /run/icestore/redis.conf
chmod 600 /run/icestore/redis.conf

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:7257"
if [ -n "${ROOT_USER_EMAIL:-}" ] && [ -n "${ROOT_USER_PASSWORD:-}" ]; then
  cred_add EMAIL "$ROOT_USER_EMAIL"
  cred_add PASSWORD "(the one you set in ROOT_USER_PASSWORD)"
else
  cred_note "Open the URL and make your admin account. The first account made is the admin."
fi
cred_note "Your deployed apps: port 7290 (http) and 7291 (https)."

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: set-up done, not starting services"
  exit 0
fi

# ---- start Docker, PostgreSQL, Redis and sshd (supervisord, as root) ----
mount --make-rshared / 2>/dev/null || true
supervisord -c /etc/supervisor/icestore.conf &
deadline=$((SECONDS + 300))
until timeout 10 docker info >/dev/null 2>&1; do
  if [ "$SECONDS" -ge "$deadline" ]; then
    log "The Docker engine inside Coolify did not start; see the dockerd lines above. Stopping."
    supervisorctl -c /etc/supervisor/icestore.conf shutdown >/dev/null 2>&1 || true
    exit 1
  fi
  sleep 2
done
docker network inspect coolify >/dev/null 2>&1 || \
  docker network create --attachable coolify >/dev/null 2>&1 || \
  log "warning: could not make the coolify Docker network"
until setpriv --reuid=postgres --regid=postgres --init-groups /usr/libexec/postgresql18/pg_isready -q -h 127.0.0.1 -p 5432 \
      && redis-cli -a "$REDIS_PASSWORD" --no-auth-warning ping >/dev/null 2>&1; do
  [ "$SECONDS" -lt "$deadline" ] || { log "PostgreSQL or Redis did not start."; exit 1; }
  sleep 2
done
# Make the coolify role and database if they are missing, and keep the
# role's password the same as secrets.env.
if [ -z "$(pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname = 'coolify'")" ]; then
  pg_psql -c "CREATE ROLE coolify LOGIN;"
fi
pg_psql -c "ALTER ROLE coolify PASSWORD '${DB_PASSWORD}';" >/dev/null
if [ -z "$(pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname = 'coolify'")" ]; then
  log "making the coolify database"
  pg_psql -c "CREATE DATABASE coolify OWNER coolify;"
fi

/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/api/health &

# ---- hand over to upstream: entrypoint.d, then s6 as PID 1, as www-data ----
# php-fpm and nginx reopen /proc/self/fd/1 and 2, which Docker gives to root.
chown www-data "/proc/$$/fd/1" "/proc/$$/fd/2"
HOME=$(awk -F: '$1 == "www-data" { print $6 }' /etc/passwd)
export HOME
cd /var/www/html
exec setpriv --reuid=www-data --regid=www-data --init-groups \
  docker-php-serversideup-entrypoint "$@"
