#!/bin/sh
# IceStore start script for Podly. Gives every install its own
# secrets: each is made on first start and kept in /app/src/instance/.icestore/, so it is
# backed up with the data and survives updates. A value set in the app
# settings wins and is written to the file. Then upstream's own start runs.
set -eu
D=/app/src/instance/.icestore
mkdir -p "$D"

# mk NAME BYTES hex|b64|pw: export NAME from the app settings or from its file.
mk() {
  n=$1; f="$D/$n"; eval "v=\${$n:-}"
  if [ -n "$v" ]; then
    printf '%s' "$v" > "$f.tmp"; mv "$f.tmp" "$f"
  elif [ ! -s "$f" ]; then
    case $3 in
      hex) head -c "$2" /dev/urandom | od -An -tx1 | tr -d ' \n' > "$f.tmp" ;;
      pw) head -c 64 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c "$2" > "$f.tmp" ;;
      *) head -c "$2" /dev/urandom | base64 | tr -d '\n' > "$f.tmp" ;;
    esac
    mv "$f.tmp" "$f"
    echo "[icestore] first start: made $n in the data folder (.icestore/$n). Back it up with the rest of the folder."
  fi
  export "$n=$(cat "$f")"
}
umask 077
mk PODLY_SECRET_KEY 32 hex
mk PODLY_ADMIN_PASSWORD 20 pw
umask 022

# The CREDENTIALS banner, printed once the app answers.
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:8726"
cred_add USERNAME "$PODLY_ADMIN_USERNAME"
cred_add PASSWORD "$PODLY_ADMIN_PASSWORD"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:5001/ &

exec "/docker-entrypoint.sh" "$@"
