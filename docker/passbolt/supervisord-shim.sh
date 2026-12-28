#!/bin/bash
# IceStore: upstream's entrypoint ends with `exec /usr/bin/supervisord -n`.
# Before the real supervisord starts:
#   - first start: makes the first admin (PASSBOLT_ADMIN_EMAIL) and prints the
#     sign-up link, also saved as /data/admin-invite.txt;
#   - stops the MariaDB that icestore-init started for the install step, so
#     supervisord can run its own.
set -uo pipefail
if [ -f /run/mysqld/icestore-temp.pid ]; then
  if [ ! -e /data/.icestore-admin-made ]; then
    email=${PASSBOLT_ADMIN_EMAIL:-admin@example.com}
    out=$(su -c "/usr/share/php/passbolt/bin/cake passbolt register_user -u '$email' -f Admin -l User -r admin" -s /bin/bash www-data 2>&1)
    link=$(printf '%s\n' "$out" | grep -o 'http[^ ]*/setup/[^ ]*' | head -1)
    if [ -n "$link" ]; then
      touch /data/.icestore-admin-made
      echo "$link" > /data/admin-invite.txt
    else
      echo "[icestore] could not make the admin user: $out"
    fi
  fi
  if [ -s /data/admin-invite.txt ]; then
    echo "############################################"
    echo "############### CREDENTIALS ################"
    echo "############################################"
    echo "# Admin: ${PASSBOLT_ADMIN_EMAIL:-admin@example.com}"
    echo "# Sign-up link: $(cat /data/admin-invite.txt)"
    echo "# Open it, install the Passbolt browser extension and choose your passphrase."
    echo "############################################"
  fi
  mariadb-admin --socket=/run/mysqld/mysqld.sock -u root shutdown >/dev/null 2>&1 || true
  i=0
  while [ -e /run/mysqld/icestore-temp.pid ] && [ "$i" -lt 60 ]; do i=$((i + 1)); sleep 1; done
fi
exec /usr/bin/supervisord.real "$@"
