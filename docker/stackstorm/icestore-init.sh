#!/bin/bash
# IceStore start script for StackStorm. Runs as root, once per start:
#
#   - /data/secrets.env: ST2_ADMIN_PASSWORD, the password of st2admin,
#     made on the first start; /data/htpasswd is written from it on every
#     start (blank ST2_ADMIN_PASSWORD keeps the saved one).
#   - /data/keys/datastore_key.json: the key that encrypts secret values in
#     the datastore; /data/ssh: the stanley user's SSH key for remote actions.
#   - /data/mongo: MongoDB; /data/st2: packs you install, their Python
#     environments and pack configs (the bundled packs are copied in fresh
#     on every start); /data/st2.user.conf: your own st2 settings.
#
# Then supervisord runs MongoDB, RabbitMQ, Redis, every st2 service and
# nginx (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/mongo" "$DATA/keys" "$DATA/ssh"
umask 077
touch "$SECRETS"

ensure_secret ST2_ADMIN_PASSWORD 9
[ -n "${ST2_ADMIN_PASSWORD:-}" ] || ST2_ADMIN_PASSWORD="Ice-$(secret ST2_ADMIN_PASSWORD)"
export ST2_ADMIN_PASSWORD
printf 'st2admin:%s\n' "$(openssl passwd -apr1 "$ST2_ADMIN_PASSWORD")" > "$DATA/htpasswd"

if [ ! -f "$DATA/keys/datastore_key.json" ]; then
  log "first start: making the datastore encryption key"
  /opt/stackstorm/st2/bin/st2-generate-symmetric-crypto-key --key-path "$DATA/keys/datastore_key.json"
fi
if [ ! -f "$DATA/ssh/stanley_rsa" ]; then
  ssh-keygen -q -t rsa -b 4096 -N '' -C stanley@stackstorm -f "$DATA/ssh/stanley_rsa"
fi
umask 022
touch "$DATA/st2.user.conf"
ln -sf "$DATA/st2.user.conf" /etc/st2/st2.user.conf

chown -R st2:st2 "$DATA/keys" "$DATA/htpasswd"
chmod 750 "$DATA/keys"; chmod 640 "$DATA/keys/datastore_key.json" "$DATA/htpasswd"
chown -R stanley:stanley "$DATA/ssh"
mkdir -p /home/stanley/.ssh
cp "$DATA/ssh/stanley_rsa.pub" /home/stanley/.ssh/authorized_keys
chown -R stanley:stanley /home/stanley/.ssh; chmod 700 /home/stanley/.ssh

# Packs: the ones in the image, copied fresh, plus the ones you installed.
mkdir -p "$DATA/st2/packs" "$DATA/st2/virtualenvs" "$DATA/st2/configs" "$DATA/st2/exports" "$DATA/st2/overrides"
for p in /opt/stackstorm/packs.dist/*; do
  rm -rf "$DATA/st2/packs/$(basename "$p")"
  cp -a "$p" "$DATA/st2/packs/"
done
chown -R root:st2packs "$DATA/st2"
chmod -R g+rw "$DATA/st2"

chown -R mongodb:mongodb "$DATA/mongo" 2>/dev/null || {
  useradd -r -M -s /usr/sbin/nologin mongodb 2>/dev/null || true
  chown -R mongodb:mongodb "$DATA/mongo"
}

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:8505"
cred_add USER "st2admin"
cred_add PASSWORD "${ST2_ADMIN_PASSWORD}"
cred_note "The password is saved in /DATA/AppData/stackstorm/data/secrets.env (with Ice- in front). The st2 command line works against http://<your ZimaOS IP>:8505/api and /auth with the same login."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
