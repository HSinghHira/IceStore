#!/bin/sh
# IceStore start script for Bitpoll. Runs as root on every start:
#
#   - /opt/config/settings.py: made on the first start with a random
#     SECRET_KEY and FIELD_ENCRYPTION_KEY, ALLOWED_HOSTS open, and a SQLite
#     database in /opt/storage. Edit it to change any setting; it is kept.
#   - Migrations, static files, then uWSGI on port 3009 (HTTP), as upstream's
#     run script does.
set -eu

log() { echo "[icestore] $*"; }

mkdir -p /opt/config /opt/storage/media /opt/static /opt/log

if [ ! -s /opt/config/settings.py ]; then
  log "first start: writing /opt/config/settings.py"
  SECRET_KEY=$(python3 -c 'import secrets; print(secrets.token_urlsafe(48))')
  FIELD_KEY=$(python3 -c 'import base64, os; print(base64.urlsafe_b64encode(os.urandom(32)).decode())')
  umask 077
  cat > /opt/config/settings.py <<PY
# Bitpoll settings, made by IceStore on the first start. Edit and restart.
import os

SECRET_KEY = '${SECRET_KEY}'
FIELD_ENCRYPTION_KEY = '${FIELD_KEY}'

DEBUG = False
ALLOWED_HOSTS = ['*']

LANGUAGE_CODE = 'en-us'
TIME_ZONE = os.environ.get('TZ') or 'UTC'

DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.sqlite3',
        'NAME': '/opt/storage/db.sqlite3',
    }
}

PIPELINE_LOCAL = {}
INSTALLED_APPS_LOCAL = []
MIDDLEWARE_LOCAL = []
PY
  umask 022
fi
chown -R www-data:www-data /opt/config /opt/storage /opt/log
chmod 640 /opt/config/settings.py

export USER=www-data HOME=/opt/bitpoll
cd /opt/bitpoll
setpriv --reuid=www-data --regid=www-data --clear-groups python3 manage.py migrate --noinput
rm -rf /opt/static/*
cp -r /opt/bitpoll/_static/* /opt/static/
[ ! -f /opt/config/favicon.ico ] || cp /opt/config/favicon.ico /opt/static/favicon.ico
exec uwsgi /etc/uwsgi/bitpoll.ini
