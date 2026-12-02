#!/bin/sh
# IceStore start script for Versity S3 Gateway. Runs once per start:
#
#   - ROOT_ACCESS_KEY / ROOT_SECRET_KEY: set in the app settings wins;
#     otherwise the ones in /iam/.icestore-root, made on first start.
#   - The S3 API listens on 7110 and the WebUI on 7109 (plain http), with
#     the posix backend serving /data (each folder there is a bucket) and
#     users kept in /iam.
#   - S3_PUBLIC_URL (optional): the S3 address your browser uses, given to
#     the WebUI. Empty lets the gateway work it out itself.
# Then upstream's entrypoint runs the gateway.
set -eu

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  case $v in PATH|HOME) ;; *) unset "$v" ;; esac
done

mkdir -p /iam /data
f=/iam/.icestore-root
if [ ! -s "$f" ]; then
  (umask 077
   { echo "ACCESS=$(head -c 10 /dev/urandom | od -An -tx1 | tr -d ' \n')"
     echo "SECRET=$(head -c 24 /dev/urandom | od -An -tx1 | tr -d ' \n')"
   } > "$f.tmp" && mv "$f.tmp" "$f")
  echo "[icestore] first start: made the root access key and secret ($f)"
fi
[ -n "${ROOT_ACCESS_KEY:-}" ] || ROOT_ACCESS_KEY=$(sed -n 's/^ACCESS=//p' "$f")
[ -n "${ROOT_SECRET_KEY:-}" ] || ROOT_SECRET_KEY=$(sed -n 's/^SECRET=//p' "$f")
export ROOT_ACCESS_KEY ROOT_SECRET_KEY

case ${S3_PUBLIC_URL:-} in
  *"[ZIMAOS-IP-ADDRESS]"*) S3_PUBLIC_URL= ;;
esac

export VGW_PORT=:7110 VGW_WEBUI_PORT=:7109 VGW_WEBUI_NO_TLS=true
[ -z "${S3_PUBLIC_URL:-}" ] || export VGW_WEBUI_GATEWAYS="$S3_PUBLIC_URL"
export VGW_IAM_DIR=/iam VGW_BACKEND=posix VGW_BACKEND_ARG=/data

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add "WEB UI" "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7109")"
cred_add "S3 ENDPOINT" "${S3_PUBLIC_URL:-$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7110")}"
cred_add "ACCESS KEY" "$ROOT_ACCESS_KEY"
cred_add "SECRET KEY" "$ROOT_SECRET_KEY"
cred_note "Root keys are also saved in /DATA/AppData/versitygw/iam/.icestore-root"
CRED_DELAY=15 /usr/local/lib/icestore/credentials.sh &

exec /usr/local/bin/docker-entrypoint.sh
