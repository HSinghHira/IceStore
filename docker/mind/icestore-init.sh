#!/bin/sh
# IceStore start script for MIND. Upstream makes the admin account (user
# "admin") with the password "admin" the first time it starts. The image reads
# that first password from MIND_ADMIN_PASSWORD instead; this script makes one
# per install, keeps it in /app/db/icestore, shows it in the CREDENTIALS banner,
# and then starts upstream's entrypoint.
#
# The password only matters when the admin account is made, on the first
# start with an empty database. Change it later in the MIND admin page.
set -eu

STATE=/app/db/icestore
log() { echo "[icestore] $*" >&2; }

FIRST=no
[ -e /app/db/MIND.db ] || FIRST=yes

mkdir -p "$STATE"
umask 077

rand() { tr -dc 'A-Za-z0-9' < /dev/urandom | head -c "$1"; }

if [ ! -s "$STATE/admin_password" ]; then
  rand 20 > "$STATE/admin_password.tmp"
  mv "$STATE/admin_password.tmp" "$STATE/admin_password"
  log "first start: made $STATE/admin_password"
fi
MIND_ADMIN_PASSWORD=$(cat "$STATE/admin_password")
export MIND_ADMIN_PASSWORD
umask 022

# ---- CREDENTIALS banner (docker/_common) ----
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7393"
cred_note "Make your own account on the sign-in page."
if [ "$FIRST" = yes ]; then
  cred_add "ADMIN USER" admin
  cred_add "ADMIN PASSWORD" "$MIND_ADMIN_PASSWORD"
  cred_note "The admin account opens the admin page. Also saved in"
  cred_note "/DATA/AppData/mind/db/icestore/admin_password"
else
  cred_note "Admin page: user admin, with the password made on first start"
  cred_note "(in /DATA/AppData/mind/db/icestore/admin_password unless you changed it)."
fi
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:8080/" &

exec "$@"
