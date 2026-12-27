#!/bin/bash
# IceStore start script for ONLYOFFICE Desktop Editors (the image's entrypoint; runs as root,
# then hands over to Kasm's start scripts as kasm-user):
#
#   - VNC_PW set in the app settings wins; blank means the one in
#     /home/kasm-user/.icestore-secrets.env, made on first start. The image's
#     own default (vncpassword) is never used.
#   - the home folder is a ZimaOS folder (root-owned when new): it is handed
#     to kasm-user (1000:1000) before the desktop starts.
#   - prints the login in a CREDENTIALS box once the desktop is up.
set -euo pipefail

HOME_DIR=/home/kasm-user
SECRETS=$HOME_DIR/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$HOME_DIR"
umask 077
touch "$SECRETS"
if ! grep -q '^VNC_PW=' "$SECRETS"; then
  echo "VNC_PW=$(head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n')" >> "$SECRETS"
  log "made a login password"
fi
umask 022
if [ -z "${VNC_PW:-}" ] || [ "$VNC_PW" = "vncpassword" ]; then
  VNC_PW=$(secret VNC_PW)
fi
export VNC_PW

# Kasm's scripts run as uid 1000 and write to the home folder.
if [ "$(stat -c %u "$HOME_DIR")" != "1000" ]; then
  chown -R 1000:1000 "$HOME_DIR"
fi
chown 1000:1000 "$SECRETS"

cred_reset
cred_add URL "https://<your ZimaOS IP>:8237"
cred_add USERNAME "kasm_user"
cred_add PASSWORD "$VNC_PW"
cred_note "Open the https address and accept the browser's warning about the self-signed certificate."
cred_note "Also saved in /DATA/AppData/onlyoffice-desktop/home/.icestore-secrets.env"
cred_note "To pick your own password, set VNC_PW in the app settings."
CRED_DELAY=30 /usr/local/lib/icestore/credentials.sh &

exec setpriv --reuid=1000 --regid=1000 --init-groups \
  /dockerstartup/kasm_default_profile.sh /dockerstartup/vnc_startup.sh /dockerstartup/kasm_startup.sh "$@"
