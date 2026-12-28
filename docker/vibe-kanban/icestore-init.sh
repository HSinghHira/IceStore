#!/bin/bash
# IceStore start script for Vibe Kanban. Runs as root, once per start:
#   - VK_PASSWORD comes from the app settings, else from /data/secrets.env
#     (made on the first start). nginx asks for it (user VK_USERNAME,
#     default admin) before anything reaches Vibe Kanban.
#   - /data/home is the vibe user's home: Vibe Kanban's database and
#     settings (~/.vibe-kanban) and the agents' sign-ins (~/.claude,
#     ~/.codex, ...). /data/repos is where your git repositories go.
#   - Vibe Kanban listens on 127.0.0.1:3001; nginx publishes it on 8080.
set -euo pipefail
DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

mkdir -p "$DATA/home" "$DATA/repos"
umask 077
touch "$SECRETS"
ensure_secret VK_PASSWORD 18
umask 022
if [ -z "${VK_PASSWORD:-}" ]; then
  VK_PASSWORD=$(secret VK_PASSWORD)
  from="Also saved in /DATA/AppData/vibe-kanban/data/secrets.env (VK_PASSWORD)."
else
  from="This is the password set in the app settings."
fi
: "${VK_USERNAME:=admin}"
printf '%s:%s\n' "$VK_USERNAME" "$(openssl passwd -apr1 "$VK_PASSWORD")" > /run/vibe-kanban.htpasswd
chown root:www-data /run/vibe-kanban.htpasswd
chmod 640 /run/vibe-kanban.htpasswd

chown vibe:vibe "$DATA/home" "$DATA/repos"
find "$DATA/home" "$DATA/repos" -maxdepth 1 ! -user vibe -exec chown -R vibe:vibe {} + 2>/dev/null || true

# Git needs a name for the commits the agents make; set one only if unset.
setpriv --reuid=vibe --regid=vibe --init-groups env HOME=/data/home sh -c '
  git config --global user.name >/dev/null || git config --global user.name "Vibe Kanban"
  git config --global user.email >/dev/null || git config --global user.email "vibe-kanban@localhost"
  git config --global --add safe.directory "*" 2>/dev/null || true
'

nginx

cred_reset
cred_add URL "http://<your ZimaOS IP>:8507"
cred_add USER "$VK_USERNAME"
cred_add PASSWORD "$VK_PASSWORD"
cred_note "$from"
/usr/local/lib/icestore/credentials.sh \
  "http://$(printf %s "$VK_USERNAME" | jq -sRr @uri):$(printf %s "$VK_PASSWORD" | jq -sRr @uri)@127.0.0.1:8080/" &

export HOST=127.0.0.1 PORT=3001 HOME=/data/home
cd "$DATA/repos"
chown vibe "/proc/$$/fd/1" "/proc/$$/fd/2" || true
exec setpriv --reuid=vibe --regid=vibe --init-groups /opt/vibe-kanban/vibe-kanban
