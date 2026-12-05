#!/bin/sh
# IceStore start script for TimeTagger:
#   - TIMETAGGER_CREDENTIALS: a value set in the app settings wins (user:bcrypt
#     pairs, comma separated). Otherwise the login in
#     /root/_timetagger/.icestore-login is used: user admin and a password made
#     on the first start, shown in the CREDENTIALS banner.
#   - Blank settings from ZimaOS are dropped, so upstream's defaults apply.
set -eu

DATA=${TIMETAGGER_DATADIR:-/root/_timetagger}
LOGIN=$DATA/.icestore-login
mkdir -p "$DATA"

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7135"

if [ -z "${TIMETAGGER_CREDENTIALS:-}" ]; then
  if [ ! -s "$LOGIN" ]; then
    (
      umask 077
      python - "$LOGIN.tmp" <<'PY'
import secrets, string, sys, bcrypt
pw = "".join(secrets.choice(string.ascii_letters + string.digits) for _ in range(20))
h = bcrypt.hashpw(pw.encode(), bcrypt.gensalt(8)).decode()
open(sys.argv[1], "w").write(f"PASSWORD={pw}\nCREDENTIALS=admin:{h}\n")
PY
    )
    mv "$LOGIN.tmp" "$LOGIN"
    echo "[icestore] first start: made the admin login in _timetagger/.icestore-login"
  fi
  TIMETAGGER_CREDENTIALS=$(sed -n 's/^CREDENTIALS=//p' "$LOGIN")
  [ -n "$TIMETAGGER_CREDENTIALS" ] || { echo "[icestore] could not make the login"; exit 1; }
  cred_add USER admin
  cred_add PASSWORD "$(sed -n 's/^PASSWORD=//p' "$LOGIN")"
else
  cred_note "Log in with the user from your TIMETAGGER_CREDENTIALS."
fi
export TIMETAGGER_CREDENTIALS
/usr/local/lib/icestore/credentials.sh &

exec "$@"
