#!/bin/bash
# One-shot run by supervisord once Plainpad answers:
#   - copies Plainpad's .env (with the APP_KEY upstream's entrypoint made)
#     to /data/plainpad.env, so the next container start reuses it;
#   - swaps the default admin password for this install's own;
#   - prints the CREDENTIALS box.
set -uo pipefail
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

i=0
until curl -fsS -o /dev/null -m 5 http://127.0.0.1/; do
  i=$((i + 1)); [ "$i" -le 200 ] || { log "Plainpad did not answer"; exit 0; }
  sleep 3
done

cp /var/www/html/.env /data/plainpad.env && chmod 600 /data/plainpad.env

state=$(ICESTORE_ADMIN_PASSWORD="$ADMIN_PASSWORD" php /usr/local/lib/icestore/set-admin.php 2>&1 | tail -1)
case $state in
  changed) log "replaced the default admin password with this install's own" ;;
  custom|none) ;;
  *) log "could not check the admin password: $state" ;;
esac

cred_reset
cred_add URL "http://<your ZimaOS IP>:7964"
if [ "$state" = custom ] && [ ! -s /data/.admin-set ]; then
  cred_note "The admin password was already changed. Sign in with the one you chose."
else
  cred_add EMAIL admin@example.org
  cred_add PASSWORD "$ADMIN_PASSWORD"
  if [ "$state" = changed ]; then
    cred_note "Change the email and password on your profile page after you sign in."
  else
    cred_note "This is the password made on the first start. If you changed it, use yours."
  fi
fi
[ "$state" != changed ] || echo 1 > /data/.admin-set
CRED_DELAY=1 /usr/local/lib/icestore/credentials.sh
