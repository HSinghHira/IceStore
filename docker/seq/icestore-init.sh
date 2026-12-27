#!/bin/sh
# IceStore start script for Seq (the image's entrypoint; runs as root):
#
#   - SEQ_FIRSTRUN_ADMINPASSWORD set in the app settings wins; blank means the
#     one in /data/.icestore-secrets.env, made on first start
#   - then upstream's /bin/seqentry runs, unchanged
set -eu

SECRETS=/data/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$(dirname "$SECRETS")"
umask 077
touch "$SECRETS"
# make_secret NAME BYTES: a random hex value, made once and kept in $SECRETS.
# (Plain /dev/urandom: not every image has openssl.)
make_secret() {
  if ! grep -q "^$1=" "$SECRETS"; then
    echo "$1=$(head -c "$2" /dev/urandom | od -An -tx1 | tr -d ' \n')" >> "$SECRETS"
    log "made $1"
  fi
}

make_secret PASSWORD 12
umask 022
[ -n "${SEQ_FIRSTRUN_ADMINPASSWORD:-}" ] || SEQ_FIRSTRUN_ADMINPASSWORD=$(secret PASSWORD)
export SEQ_FIRSTRUN_ADMINPASSWORD
user="${SEQ_FIRSTRUN_ADMINUSERNAME:-admin}"

cred_reset
cred_add URL "http://<your ZimaOS IP>:8222"
cred_add USERNAME "$user"
cred_add PASSWORD "$SEQ_FIRSTRUN_ADMINPASSWORD"
cred_note "Also saved in /DATA/AppData/seq/data/.icestore-secrets.env"
cred_note "Set on the first start only; change it later in Seq."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:80/health" &

exec /bin/seqentry "$@"
