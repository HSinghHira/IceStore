#!/usr/bin/with-contenv bash
# shellcheck shell=bash
# IceStore: give Baby Buddy's first user (admin / admin) this install's
# password, once, while it still has the default one.
cd /app/www/public || exit 0
[ -n "${ICESTORE_ADMIN_PASSWORD:-}" ] || exit 0
export DJANGO_SETTINGS_MODULE="babybuddy.settings.base" \
    ALLOWED_HOSTS="${ALLOWED_HOSTS:-*}" \
    SECRET_KEY="${SECRET_KEY:-$(cat /config/.secretkey)}"
python3 manage.py shell -c '
import os
from django.contrib.auth import get_user_model
u = get_user_model().objects.filter(username="admin").first()
if u is not None and u.check_password("admin"):
    u.set_password(os.environ["ICESTORE_ADMIN_PASSWORD"])
    u.save()
    print("[icestore] set the admin password from the CREDENTIALS box")
' || echo "[icestore] could not set the admin password; sign in with admin / admin and change it"
