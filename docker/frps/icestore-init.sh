#!/bin/sh
# IceStore start script for frp Server. Runs once per start, as root:
#
#   DASHBOARD_PASSWORD and FRP_TOKEN set in the app settings win; blank means
#   the ones in /data/.icestore-secrets.env, made on the first start.
#   /data/frps.toml is written once and reads both from the environment, so
#   your own edits to it are kept.
#
# Settings left empty in ZimaOS arrive as empty strings, which count as
# "not set" here. Then upstream's command runs, unchanged.
set -eu

SECRETS=/data/.icestore-secrets.env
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
keep DASHBOARD_PASSWORD 12
keep FRP_TOKEN 24
CONF=/data/frps.toml
if [ ! -s "$CONF" ]; then
  cat > "$CONF" <<EOF
# frps settings, made by IceStore on the first start. Edit and restart the
# app to change them. Reference: https://github.com/fatedier/frp
bindPort = 7000

auth.method = "token"
auth.token = "{{ .Envs.FRP_TOKEN }}"

webServer.addr = "0.0.0.0"
webServer.port = 7500
webServer.user = "admin"
webServer.password = "{{ .Envs.DASHBOARD_PASSWORD }}"
EOF
  log "first start: wrote /data/frps.toml"
fi

cred_reset
cred_add DASHBOARD "http://<your ZimaOS IP>:8339"
cred_add USERNAME admin
cred_add PASSWORD "$DASHBOARD_PASSWORD"
cred_add "CLIENT PORT" 8340
cred_add TOKEN "$FRP_TOKEN"
cred_note "Put serverPort = 8340 and auth.token in your frpc.toml."
cred_note "Also saved in /DATA/AppData/frps/data/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:7500/ &

exec "$@"
