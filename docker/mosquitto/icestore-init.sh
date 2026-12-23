#!/bin/sh
# IceStore start script for Eclipse Mosquitto. Runs as root, once per start:
#
#   - first start: /mosquitto/config/mosquitto.conf with listeners on 1883
#     (MQTT) and 9001 (WebSockets), sign-in required, persistence on. It is
#     yours to edit afterwards; it is never overwritten.
#   - the MQTT_USER account (default "mqtt") in /mosquitto/config/passwd,
#     with MQTT_PASSWORD or, when that is blank, a password made on the first
#     start and kept in /mosquitto/config/icestore-secrets.env. Other users
#     you add to passwd are left alone.
#
# Then upstream's entrypoint fixes the owner of /mosquitto and starts it.
set -eu

CONF=/mosquitto/config
SECRETS=$CONF/icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$CONF" /mosquitto/data /mosquitto/log
(umask 077; touch "$SECRETS")

if [ ! -s "$CONF/mosquitto.conf" ]; then
  log "first start: writing $CONF/mosquitto.conf"
  cat > "$CONF/mosquitto.conf" <<'CONFEOF'
# Written by IceStore on the first start. Edit it as you like; it is never
# overwritten. Delete it to get this default back on the next start.
persistence true
persistence_location /mosquitto/data/
log_dest stdout

# Everyone must sign in. Users and passwords are in /mosquitto/config/passwd.
allow_anonymous false
password_file /mosquitto/config/passwd

# MQTT
listener 1883

# MQTT over WebSockets
listener 9001
protocol websockets
CONFEOF
fi

USER_NAME=${MQTT_USER:-mqtt}
ensure_secret MQTT_PASSWORD 16
PASS=${MQTT_PASSWORD:-}
[ -n "$PASS" ] || PASS=$(secret MQTT_PASSWORD)
[ -n "$PASS" ] || { log "could not make the MQTT password"; exit 1; }

touch "$CONF/passwd"
mosquitto_passwd -b "$CONF/passwd" "$USER_NAME" "$PASS"
chown mosquitto:mosquitto "$CONF/passwd"
chmod 0700 "$CONF/passwd"

cred_reset
cred_add "MQTT" "mqtt://<your ZimaOS IP>:7911"
cred_add "WEBSOCKETS" "ws://<your ZimaOS IP>:7912"
cred_add USER "$USER_NAME"
cred_add PASSWORD "$PASS"
CRED_DELAY=3 /usr/local/lib/icestore/credentials.sh &

exec /docker-entrypoint.sh "$@"
