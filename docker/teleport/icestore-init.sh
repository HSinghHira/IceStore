#!/bin/sh
# IceStore start script for Teleport. Runs as root, once per start:
#   - /data/teleport.yaml, if you made one, is used as it is. Otherwise the
#     config is written on every start from the app settings: cluster name
#     (fixed after the first start), PUBLIC_ADDR, one web port (3080) for the
#     web UI, SSH, database and app access (TLS routing), OTP second factor.
#     Without your own certificate the proxy uses a self-signed one.
#   - first start: once Teleport answers, makes the admin user and prints the
#     invite link (valid one hour) in the log and in /data/admin-invite.txt.
set -eu

DATA=/data
mkdir -p "$DATA/teleport" /etc/teleport
CONF=/etc/teleport/teleport.yaml

[ -n "${TELEPORT_CLUSTER_NAME:-}" ] || TELEPORT_CLUSTER_NAME=icestore
[ -n "${PUBLIC_ADDR:-}" ] || PUBLIC_ADDR=localhost:3080
PUBLIC_ADDR=${PUBLIC_ADDR#https://}
PUBLIC_ADDR=${PUBLIC_ADDR#http://}
PUBLIC_ADDR=${PUBLIC_ADDR%/}
[ -n "${TELEPORT_ADMIN:-}" ] || TELEPORT_ADMIN=admin
[ -n "${TELEPORT_LOG_LEVEL:-}" ] || TELEPORT_LOG_LEVEL=INFO

if [ -s "$DATA/teleport.yaml" ]; then
  echo "[icestore] using your /data/teleport.yaml"
  cp "$DATA/teleport.yaml" "$CONF"
else
  cat > "$CONF" <<YAML
version: v3
teleport:
  nodename: $TELEPORT_CLUSTER_NAME
  data_dir: $DATA/teleport
  log:
    output: stderr
    severity: $TELEPORT_LOG_LEVEL
auth_service:
  enabled: "yes"
  listen_addr: 0.0.0.0:3025
  cluster_name: $TELEPORT_CLUSTER_NAME
  proxy_listener_mode: multiplex
  authentication:
    type: local
    second_factor: otp
ssh_service:
  enabled: "no"
proxy_service:
  enabled: "yes"
  web_listen_addr: 0.0.0.0:3080
  public_addr: $PUBLIC_ADDR
YAML
fi

# First admin: wait for the auth service, then add the user once.
(
  i=0
  until tctl -c "$CONF" status >/dev/null 2>&1; do
    i=$((i + 1)); [ "$i" -lt 120 ] || exit 0
    sleep 3
  done
  if [ ! -e "$DATA/.icestore-admin-made" ]; then
    if out=$(tctl -c "$CONF" users add "$TELEPORT_ADMIN" --roles=editor,access,auditor --logins=root 2>&1); then
      touch "$DATA/.icestore-admin-made"
      link=$(echo "$out" | grep -o 'https://[^ ]*invite[^ ]*' | head -1)
      echo "$link" > "$DATA/admin-invite.txt"
      echo "############################################"
      echo "############### CREDENTIALS ################"
      echo "############################################"
      echo "# Admin user: $TELEPORT_ADMIN"
      echo "# Invite link (valid one hour): $link"
      echo "# Open it, set a password and scan the OTP code with an authenticator app."
      echo "# Expired? Run in the container: tctl users reset $TELEPORT_ADMIN"
      echo "############################################"
    else
      echo "[icestore] could not add the admin user: $out"
    fi
  fi
) &

exec "$@"
