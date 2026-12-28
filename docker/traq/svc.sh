#!/bin/bash
# Starts one traQ service for supervisord. Usage: traq-svc <name>
set -euo pipefail
svc=${1:?usage: traq-svc <name>}

case $svc in
  mariadb)
    exec mariadbd --no-defaults --user=mysql --datadir=/data/mysql --bind-address=127.0.0.1 \
      --port=3306 --socket=/run/mysqld/mysqld.sock --character-set-server=utf8mb4 \
      --collation-server=utf8mb4_general_ci --skip-name-resolve
    ;;
  traq)
    deadline=$((SECONDS + 300))
    until mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[traq] gave up waiting for MariaDB"; exit 1; }
      sleep 2
    done
    cd /data/storage
    chown traq:traq "/proc/$$/fd/1" "/proc/$$/fd/2" || true
    exec setpriv --reuid=traq --regid=traq --init-groups /usr/local/bin/traQ serve
    ;;
  caddy)
    export XDG_DATA_HOME=/data/caddy XDG_CONFIG_HOME=/tmp/caddy-config
    # Upstream's start script: copies the UI files and the override config,
    # then runs Caddy with /etc/caddy/Caddyfile.
    exec /startup.sh
    ;;
  admin)
    # traQ makes its first user "traq" with the password "traq". While that
    # still works, change it to ADMIN_PASSWORD from /data/secrets.env.
    for _ in $(seq 1 120); do
      curl -fsS -o /dev/null http://127.0.0.1:3000/api/v3/version && break
      sleep 2
    done
    jar=$(mktemp)
    if curl -fsS -o /dev/null -c "$jar" -H 'Content-Type: application/json' \
         -d '{"name":"traq","password":"traq"}' http://127.0.0.1:3000/api/v3/login; then
      body=$(jq -nc --arg p "$ADMIN_PASSWORD" '{password:"traq",newPassword:$p}')
      if curl -fsS -o /dev/null -b "$jar" -X PUT -H 'Content-Type: application/json' \
           -d "$body" http://127.0.0.1:3000/api/v3/users/me/password; then
        echo "[traq] the admin password is set"
      else
        echo "[traq] could not change the admin password; sign in as traq / traq and change it"
      fi
    fi
    rm -f "$jar"
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
