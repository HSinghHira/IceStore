#!/bin/sh
# IceStore start script for Oxynote.
#
#   - Every blank OXYNOTE_* variable is dropped. ZimaOS passes a variable
#     added with no value as an empty string, and Oxynote refuses to boot
#     on a half-set feature group.
#   - OXYNOTE_PUBLIC_URL still holding [ZIMAOS-IP-ADDRESS] is replaced by
#     http://localhost:7272 so the app starts, and the log says to set it:
#     sign-in from another device needs the real address.
#   - The bind folder ZimaOS makes is root-owned; it is given to the
#     oxynote user (65532), which upstream runs everything as.
#   - Oxynote makes its own secrets in /oxynote/data/secrets on first boot.
set -eu

DATA=${OXYNOTE_DATA:-/oxynote/data}
PORT=7272
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

for v in $(env | sed -n 's/^\(OXYNOTE_[A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

url_note=""
case ${OXYNOTE_PUBLIC_URL:-} in
  *ZIMAOS-IP-ADDRESS*)
    log "OXYNOTE_PUBLIC_URL still has [ZIMAOS-IP-ADDRESS]: set it to http://<your ZimaOS IP>:$PORT in the app settings, or sign-in only works on this server itself."
    url_note="OXYNOTE_PUBLIC_URL is not set yet. Set it to http://<your ZimaOS IP>:$PORT in the app settings and restart, or you can't sign in from other devices."
    export OXYNOTE_PUBLIC_URL="http://localhost:$PORT" ;;
  "")
    export OXYNOTE_PUBLIC_URL="http://localhost:$PORT" ;;
esac

mkdir -p "$DATA"
if [ "$(stat -c %u "$DATA")" != 65532 ]; then
  chown -R 65532:65532 "$DATA"
fi

cred_reset
cred_add URL "$(cred_url "$OXYNOTE_PUBLIC_URL")"
if [ ! -d "$DATA/postgres" ] && [ -z "${OXYNOTE_DB_DSN:-}" ]; then
  cred_add EMAIL "admin@example.com"
  cred_add PASSWORD "oxynote-admin-1234"
  cred_note "This is Oxynote's first login for every new install. Sign in and change the email and password in the settings straight away."
else
  cred_note "First login: admin@example.com / oxynote-admin-1234, until you change it in the settings (do it now if you haven't)."
fi
[ -z "$url_note" ] || cred_note "$url_note"
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:8080/auth-realtime/api/auth-config" &

# Let the oxynote user write to Docker's stdout and stderr.
chown 65532 "/proc/$$/fd/1" "/proc/$$/fd/2"
exec setpriv --reuid=65532 --regid=65532 --clear-groups "$@"
