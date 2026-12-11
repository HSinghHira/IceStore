#!/bin/sh
# IceStore start script for Haraka v4.
#
#   - Every blank variable is dropped, so upstream's default is used.
#   - On the first start HARAKA_DOMAIN must be your real mail domain:
#     quickstart writes the whole install (DKIM key, DNS records, the first
#     admin admin@<domain>) for it, so a placeholder is refused.
#   - /data is given to the image's `node` user, then upstream's entrypoint
#     runs as it. It writes the admin password to /data/admin.password.
set -eu

LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

ROOT=${ICESTORE_ROOT:-/data}
domain=${HARAKA_DOMAIN:-}
if [ ! -f "$ROOT/config/services" ]; then
  case "$domain" in
    ""|example.com|*"["*|*" "*)
      log "Set HARAKA_DOMAIN to your own mail domain (like mydomain.com) in the app settings, then start the app again."
      log "Haraka writes its first setup, DKIM key and DNS records for that domain."
      [ -n "${AIO_DRY_RUN:-}" ] && exit 0
      sleep 60
      exit 1
      ;;
  esac
fi

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: domain=$domain"
  exit 0
fi

chown -R node:node /data

if [ -f /data/config/me ]; then host=$(head -n1 /data/config/me); else host=${HARAKA_HOST:-mail.$domain}; fi
admin=${HARAKA_ADMIN:-admin@${domain:-your-domain}}
cred_reset
cred_add "Admin UI" "https://[ZIMAOS-IP-ADDRESS]:7248/admin/"
cred_add "Webmail" "https://[ZIMAOS-IP-ADDRESS]:7248/webmail/"
cred_add "Mail host" "$host"
cred_add "Admin" "$admin"
cred_note "The first admin password is in the file /DATA/AppData/haraka/data/admin.password (Files app)."
cred_note "The browser warns about the certificate (self-signed) until you add your own."
cred_note "The DNS records to publish are in the admin UI under Domains."
/usr/local/lib/icestore/credentials.sh &

exec setpriv --reuid=node --regid=node --init-groups "$@"
