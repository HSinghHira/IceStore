#!/bin/sh
# IceStore start script for YaCy. Upstream's image ships the admin login
# admin / yacy. This script gives each install its own password:
#
#   - YACY_ADMIN_PASSWORD set (from the app settings): that password is
#     written to YaCy's settings on every start.
#   - Blank or missing: the password in DATA/.admin_password, or a new random
#     one on first start. It is only written to YaCy's settings while they
#     still hold upstream's default (a new install, or one from before this
#     script), so a password you change in YaCy later is kept.
#
# Then it hands /opt/yacy_search_server/DATA to the yacy user and starts
# upstream's command as that user.
set -eu

APP=/opt/yacy_search_server
DATA=$APP/DATA
CONF=$DATA/SETTINGS/yacy.conf
INIT=$APP/defaults/yacy.init
PASS_FILE=$DATA/.admin_password
DEFAULT_HASH="MD5:8cffbc0d66567a0987a4aba1ec46d63c"
log() { echo "[icestore] $*"; }

mkdir -p "$DATA/SETTINGS"

umask 077
made=0
if [ -n "${YACY_ADMIN_PASSWORD:-}" ]; then
  PASSWORD=$YACY_ADMIN_PASSWORD
  # Saved too, so the banner still shows it if the variable is cleared later.
  printf '%s' "$PASSWORD" > "$PASS_FILE.tmp"
  mv "$PASS_FILE.tmp" "$PASS_FILE"
elif [ -s "$PASS_FILE" ]; then
  PASSWORD=$(cat "$PASS_FILE")
else
  head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$PASS_FILE.tmp"
  mv "$PASS_FILE.tmp" "$PASS_FILE"
  PASSWORD=$(cat "$PASS_FILE")
  made=1
  log "first start: made a random admin password (.admin_password in the data folder)."
fi
umask 022

# YaCy's hash: "MD5:" + md5("<user>:<realm>:<password>"), made by YaCy's own
# Digest class so it always matches what YaCy checks.
conf_value() { grep "^$1 *=" "$2" 2>/dev/null | head -n 1 | sed 's/^[^=]*= *//' | tr -d '\r'; }
src=$INIT
[ -f "$CONF" ] && src=$CONF
user=$(conf_value adminAccountUserName "$src"); [ -n "$user" ] || user=admin
realm=$(conf_value adminRealm "$src"); [ -n "$realm" ] || realm=YaCy
hex=$(java -cp "$APP/lib/yacycore.jar" net.yacy.cora.order.Digest -strfhex "$user:$realm:$PASSWORD" | head -n 1)
applied=1
if [ -z "$hex" ]; then
  applied=0
  log "could not make the admin password hash; YaCy keeps its current password."
else
  HASH="MD5:$hex"
  set_hash() { sed -i "s|^adminAccountBase64MD5 *=.*|adminAccountBase64MD5=$HASH|" "$1"; }
  # New installs copy yacy.init into yacy.conf on first start.
  set_hash "$INIT"
  if [ -f "$CONF" ]; then
    current=$(conf_value adminAccountBase64MD5 "$CONF")
    if [ -n "${YACY_ADMIN_PASSWORD:-}" ] || [ "$current" = "$DEFAULT_HASH" ] || [ -z "$current" ]; then
      if grep -q "^adminAccountBase64MD5" "$CONF"; then set_hash "$CONF"
      else printf 'adminAccountBase64MD5=%s\n' "$HASH" >> "$CONF"; fi
    fi
  fi
fi

# ZimaOS makes the data folder as root; YaCy runs as yacy.
if [ "$(stat -c %U "$DATA")" != yacy ]; then
  chown -R yacy:yacy "$DATA"
fi
chown yacy:yacy "$DATA/SETTINGS"
[ ! -f "$CONF" ] || chown yacy:yacy "$CONF"
chown root:root "$PASS_FILE" 2>/dev/null || true

# CREDENTIALS banner (docker/_common).
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7269"
cred_add USERNAME "$user"
if [ "$applied" = 0 ]; then
  cred_note "The password could not be set this time; sign in with the one YaCy already has (admin / yacy on a new install) and change it under Accounts."
elif [ -n "${YACY_ADMIN_PASSWORD:-}" ]; then
  cred_add PASSWORD "$PASSWORD"
elif [ "$made" = 1 ]; then
  cred_add PASSWORD "$PASSWORD"
  cred_note "Also saved in /DATA/AppData/yacy/data/.admin_password."
else
  cred_add PASSWORD "$PASSWORD"
  cred_note "Also saved in /DATA/AppData/yacy/data/.admin_password. If you changed it in YaCy, use your new one."
fi
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:8090/" &

# Let the yacy user write the log to Docker's stdout and stderr.
chown yacy "/proc/$$/fd/1" "/proc/$$/fd/2"
exec setpriv --reuid=yacy --regid=yacy --init-groups /__cacert_entrypoint.sh "$@"
