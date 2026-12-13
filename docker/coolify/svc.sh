#!/bin/bash
# Starts one of the services supervisord runs next to Coolify.
# Usage: coolify-svc <postgres|redis|docker|sshd>
set -euo pipefail
svc=${1:?usage: coolify-svc <name>}

PGBIN=/usr/libexec/postgresql18

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/icestore/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  redis)
    exec setpriv --reuid=redis --regid=redis --init-groups redis-server /run/icestore/redis.conf
    ;;
  docker)
    # Left over from a container that was killed, not stopped.
    rm -f /var/run/docker.pid /var/run/docker/containerd/containerd.pid
    exec dockerd --config-file /etc/docker/daemon.json
    ;;
  sshd)
    exec /usr/sbin/sshd -D -e -f /etc/ssh/sshd_config
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
