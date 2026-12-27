#!/bin/sh
# IceStore start script for ActiveMQ Artemis. Runs once per start, as root:
#
#   ARTEMIS_PASSWORD set in the app settings wins; blank means the one in
#   /var/lib/artemis-instance/.icestore-secrets.env, made on the first start.
#   Artemis only uses it when it makes the broker instance (the first start).
#
# Settings left empty in ZimaOS arrive as empty strings, which count as
# "not set" here. Then upstream's command runs, unchanged.
set -eu

SECRETS=/var/lib/artemis-instance/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$(dirname "$SECRETS")"
umask 077
touch "$SECRETS"

# rnd BYTES: random hex. Read from /dev/urandom, so no openssl is needed.
rnd() { head -c "$1" /dev/urandom | od -An -tx1 | tr -d ' \n'; }

# keep NAME BYTES: the value set in the app settings wins; blank means the one
# saved in $SECRETS, made on the first start. Exports NAME.
keep() {
  eval "_v=\${$1:-}"
  if [ -z "$_v" ]; then
    if ! grep -q "^$1=" "$SECRETS"; then
      echo "$1=$(rnd "$2")" >> "$SECRETS"
      log "first start: made $1 (saved in the data folder)"
    fi
    _v=$(secret "$1")
  fi
  eval "$1=\$_v"
  export "$1"
}
umask 022
keep ARTEMIS_PASSWORD 12
[ -n "${ARTEMIS_USER:-}" ] || ARTEMIS_USER=artemis
export ARTEMIS_USER

cred_reset
cred_add CONSOLE "http://<your ZimaOS IP>:8345/console"
cred_add USERNAME "$ARTEMIS_USER"
cred_add PASSWORD "$ARTEMIS_PASSWORD"
cred_add "BROKER PORT" 8346
cred_note "The broker port speaks CORE, AMQP, OpenWire, MQTT and STOMP."
cred_note "Also saved in /DATA/AppData/artemis/instance/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8161/console/ &

cd /var/lib/artemis-instance
exec "$@"
