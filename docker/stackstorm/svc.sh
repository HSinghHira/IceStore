#!/bin/bash
# Starts one StackStorm service for supervisord. Usage: st2-svc <name>
set -euo pipefail
svc=${1:?usage: st2-svc <name>}

CONF=(--config-file=/etc/st2/st2.conf --config-file=/etc/st2/st2.docker.conf --config-file=/etc/st2/st2.user.conf)

wait_port() { until (exec 3<>"/dev/tcp/127.0.0.1/$1") 2>/dev/null; do sleep 2; done; }

case $svc in
  mongo)
    exec setpriv --reuid=mongodb --regid=mongodb --init-groups /usr/bin/mongod \
      --dbpath /data/mongo --bind_ip 127.0.0.1 --port 27017 --quiet \
      --wiredTigerCacheSizeGB 0.5
    ;;
  rabbitmq)
    # Queues are rebuilt by st2 on every start, so RabbitMQ keeps nothing.
    export RABBITMQ_NODENAME=rabbit@localhost RABBITMQ_NODE_IP_ADDRESS=127.0.0.1 \
           RABBITMQ_DIST_PORT=25672 ERL_EPMD_ADDRESS=127.0.0.1 HOME=/var/lib/rabbitmq
    exec /usr/sbin/rabbitmq-server
    ;;
  redis)
    exec setpriv --reuid=redis --regid=redis --init-groups redis-server --bind 127.0.0.1 \
      --port 6379 --save "" --appendonly no --protected-mode yes
    ;;
  register)
    # Registers the packs' actions, rules and sensors in the database once
    # the services are up, and makes the packs' Python environments.
    wait_port 27017; wait_port 5672; wait_port 9101
    /opt/stackstorm/st2/bin/st2-register-content "${CONF[@]}" --register-all \
      --register-setup-virtualenvs --register-no-fail-on-failure
    echo "[st2] packs registered"
    ;;
  nginx)
    wait_port 9101
    exec nginx -g 'daemon off;'
    ;;
  st2*)
    wait_port 27017; wait_port 5672; wait_port 6379
    exec "/opt/stackstorm/st2/bin/$svc" "${CONF[@]}"
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
