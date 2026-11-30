#!/bin/bash
# IceStore start script for Discourse. Runs as root before upstream's
# /sbin/boot (runit: nginx, unicorn with Sidekiq, and the PostgreSQL, Redis
# and icestore-setup services this image adds).
#   - PUBLIC_URL gives Discourse its hostname (and port, and https). While it
#     still holds the placeholder, nginx shows a page saying how to set it
#     and nothing else starts: Discourse would put the wrong address in
#     every link and refuse sign-ins from the real one.
#   - First start: makes the first admin's password (kept in
#     /shared/icestore); icestore-setup makes that admin once Discourse is up.
set -euo pipefail

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

# ZimaOS passes settings left empty as empty strings; drop them so the
# defaults apply (Discourse would read DISCOURSE_SMTP_ADDRESS= as set).
for v in $(env | sed -n 's/^\([A-Za-z][A-Za-z0-9_]*\)=$/\1/p'); do
  case $v in PATH|HOME|DISCOURSE_DB_HOST|DISCOURSE_DB_PORT) ;; *) unset "$v" ;; esac
done

PUBLIC_URL=${PUBLIC_URL:-}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) case $PUBLIC_URL in *'[ZIMAOS-IP-ADDRESS]'*) PUBLIC_URL= ;; esac ;;
  *) PUBLIC_URL= ;;
esac
if [ -z "$PUBLIC_URL" ]; then
  log "PUBLIC_URL is not set. In the ZimaOS app settings set it to"
  log "http://<your ZimaOS IP>:7029 (or https://forum.example.com behind a reverse"
  log "proxy), save, and the app restarts with it."
  mkdir -p /tmp/guard
  cat > /tmp/guard/index.html <<'HTML'
<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width">
<title>Discourse: one more step</title>
<body style="font:16px/1.5 system-ui,sans-serif;max-width:40rem;margin:3rem auto;padding:0 1rem">
<h1>One more step</h1>
<p>Discourse needs to know the address people use to open it.</p>
<ol>
<li>In ZimaOS, open this app's settings.</li>
<li>Set <b>PUBLIC_URL</b> to <code>http://YOUR-ZIMAOS-IP:7029</code>
(for example <code>http://192.168.1.20:7029</code>), or to
<code>https://forum.example.com</code> if a reverse proxy with your domain
points at port 7029.</li>
<li>Save. The app restarts and sets itself up (5 to 10 minutes the first time).</li>
</ol>
</body>
HTML
  cat > /tmp/guard/nginx.conf <<'NGINX'
daemon off;
worker_processes 1;
error_log /dev/stderr warn;
pid /tmp/guard/nginx.pid;
events { worker_connections 64; }
http {
  access_log off;
  server {
    listen 80 default_server;
    root /tmp/guard;
    location /srv/status { return 503; }
    location / { try_files /index.html =404; default_type text/html; }
  }
}
NGINX
  exec nginx -c /tmp/guard/nginx.conf
fi

proto=${PUBLIC_URL%%://*}
hostport=${PUBLIC_URL#*://}
hostport=${hostport%%/*}
case $hostport in
  \[*\]:*) host=${hostport%:*}; port=${hostport##*:} ;;
  \[*\]) host=$hostport; port= ;;
  *:*) host=${hostport%%:*}; port=${hostport##*:} ;;
  *) host=$hostport; port= ;;
esac
case "$proto:$port" in http:80|https:443) port= ;; esac
case ${PUBLIC_URL#*://} in
  */?*) log "PUBLIC_URL has a path; Discourse in a subfolder is not supported here, the path is ignored" ;;
esac

export DISCOURSE_HOSTNAME=$host
export ICESTORE_PORT=$port
export ICESTORE_HTTPS=$([ "$proto" = https ] && echo 1 || echo 0)
log "Discourse works at $PUBLIC_URL (open it at exactly that address)"

# ---- folders in /shared ----
mkdir -p /shared/icestore /shared/log/rails /shared/uploads /shared/backups
chown discourse:www-data /shared/uploads /shared/backups
chown -R discourse:www-data /shared/log/rails
chown discourse /shared/icestore
chmod 700 /shared/icestore

# ---- first admin ----
export ICESTORE_ADMIN_USERNAME=${ADMIN_USERNAME:-forumadmin}
export ICESTORE_ADMIN_EMAIL=${ADMIN_EMAIL:-admin@example.com}
export DISCOURSE_DEVELOPER_EMAILS=${DISCOURSE_DEVELOPER_EMAILS:-$ICESTORE_ADMIN_EMAIL}
pw=/shared/icestore/admin-password
if [ ! -s "$pw" ]; then
  # 24 characters: Discourse wants at least 15 for admins
  (umask 077; openssl rand -hex 12 > "$pw")
  log "first start: made the first admin's password"
fi
chown discourse "$pw"
chmod 600 "$pw"

# Smaller defaults than upstream's (3 web workers) for a home server; set
# UNICORN_WORKERS in the app settings for more.
export UNICORN_WORKERS=${UNICORN_WORKERS:-2}
# No email server set: let Discourse start anyway (sign-up emails won't go
# out; the admin made here needs none).
[ -n "${DISCOURSE_SMTP_ADDRESS:-}" ] || export DISCOURSE_SKIP_EMAIL_SETUP=1

if [ -f /shared/icestore/admin-created ]; then
  first=0
else
  first=1
  log "first start: PostgreSQL, Redis and the database migrations take 5 to 10 minutes"
fi

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add USERNAME "$ICESTORE_ADMIN_USERNAME"
cred_add EMAIL "$ICESTORE_ADMIN_EMAIL"
cred_add PASSWORD "$(cat "$pw")"
if [ "$first" = 1 ]; then
  cred_note "The first admin is made a minute after this box appears; sign in with the user name or email."
fi
cred_note "Change the password after signing in (avatar > Preferences > Security)."
cred_note "Without an email server (DISCOURSE_SMTP_* settings) new members can't confirm their accounts."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1/srv/status &

exec "$@"
