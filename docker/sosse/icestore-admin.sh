#!/bin/bash
# IceStore: make SOSSE's first admin with a password unique to this
# install, in place of upstream's admin / admin. Runs from upstream's
# /run.sh after the database migrations, on every start.
set -eu

PW_FILE=/etc/sosse/.admin_password
USER_NAME=${SOSSE_ADMIN_USER:-admin}

if [ ! -s "$PW_FILE" ]; then
  if [ -n "${SOSSE_ADMIN_PASSWORD:-}" ]; then
    pw=$SOSSE_ADMIN_PASSWORD
  else
    pw=$(openssl rand -base64 18 | tr -dc 'A-Za-z0-9' | cut -c1-20)
  fi
  [ -n "$pw" ] || { echo "[icestore] could not make a password" >&2; exit 1; }
  # Only when the database has no user yet, like upstream's default_admin.
  made=$(ICE_USER="$USER_NAME" ICE_PW="$pw" /venv/bin/sosse-admin shell -c '
import os
from django.contrib.auth.models import User
if User.objects.count() == 0:
    u = User.objects.create(username=os.environ["ICE_USER"], is_superuser=True, is_staff=True, is_active=True)
    u.set_password(os.environ["ICE_PW"])
    u.save()
    print("made")
else:
    print("exists")
' 2>/dev/null | tail -1)
  if [ "$made" = "made" ]; then
    umask 077
    printf '%s\n' "$pw" > "$PW_FILE"
    echo "[icestore] first start: made the admin $USER_NAME"
  else
    echo "[icestore] the database already has users; no admin made"
  fi
fi

if [ -s "$PW_FILE" ]; then
  echo "=============================== CREDENTIALS ==============================="
  echo "  SOSSE admin"
  echo "  User name: $USER_NAME"
  echo "  Password:  $(cat "$PW_FILE")"
  echo "  (kept in /etc/sosse/.admin_password; change it in the admin page)"
  echo "==========================================================================="
fi
