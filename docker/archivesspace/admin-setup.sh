#!/bin/bash
# One-time job: upstream makes the first user admin/admin. Once the backend
# answers, sign in with that default and give admin the password aio-init made
# for this install (NEW_ADMIN_PASSWORD, shown in the CREDENTIALS box). A marker
# file in the data folder makes sure it runs only once; if admin/admin no
# longer works (someone changed it already), it leaves the password alone.
set -u
API=http://127.0.0.1:8089
MARK=/archivesspace/data/.icestore-admin-password

if [ ! -f "$MARK" ]; then
  s=""
  for _ in $(seq 1 180); do
    out=$(wget -qO- --post-data= "$API/users/admin/login?password=admin" 2>/dev/null)
    s=$(printf '%s' "$out" | sed -n 's/.*"session":"\([^"]*\)".*/\1/p')
    [ -n "$s" ] && break
    # A 403 means the backend is up but admin/admin is gone.
    if wget -S -qO- --post-data= "$API/users/admin/login?password=admin" 2>&1 | grep -q " 403"; then
      break
    fi
    sleep 10
  done
  if [ -n "$s" ]; then
    if wget -qO /tmp/admin.json --header="X-ArchivesSpace-Session: $s" "$API/users/1" &&
       wget -qO- --header="X-ArchivesSpace-Session: $s" --header="Content-Type: application/json" \
         --post-file=/tmp/admin.json "$API/users/1?password=$NEW_ADMIN_PASSWORD" >/dev/null; then
      echo "setup: admin password set (see the CREDENTIALS box)"
      touch "$MARK"
    else
      echo "setup: could not set the admin password; trying again on the next start"
    fi
    rm -f /tmp/admin.json
  else
    echo "setup: admin/admin no longer works; leaving the admin password as it is"
    touch "$MARK"
  fi
fi
exec sleep infinity
