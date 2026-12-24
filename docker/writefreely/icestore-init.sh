#!/bin/sh
# IceStore start script for WriteFreely (runs as root, then as "daemon").
#
#   /data/config.ini      written on the first start from the WF_* settings;
#                         later changes in Admin > Settings are kept. Only
#                         [app] host (PUBLIC_URL) and the paths are set again
#                         on every start.
#   /data/keys/           the cookie, CSRF and email keys (first start)
#   /data/writefreely.db  the SQLite database
#   /data/secrets.env     the first admin's password
set -eu

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

WF=/go/cmd/writefreely/writefreely
DATA=/data
CFG=$DATA/config.ini
mkdir -p "$DATA/keys"
SECRETS=$DATA/secrets.env
umask 077
touch "$SECRETS"
ensure_secret ADMIN_PASSWORD_GEN 9
ensure_secret HASH_SEED 16
umask 022

[ -n "${ADMIN_USER:-}" ] || ADMIN_USER=admin
[ -n "${ADMIN_PASSWORD:-}" ] || ADMIN_PASSWORD=$(secret ADMIN_PASSWORD_GEN)

url=${PUBLIC_URL:-}
case $url in
  ""|*'[ZIMAOS-IP-ADDRESS]'*)
    log "PUBLIC_URL is not set to your ZimaOS address; using http://localhost:7461 for now. Set PUBLIC_URL to http://<your ZimaOS IP>:7461 in the app settings."
    url=http://localhost:7461 ;;
esac
url=${url%/}

yn() { case ${1:-} in true|1|yes|on) echo true ;; false|0|no|off) echo false ;; *) echo "$2" ;; esac; }

if [ ! -s "$CFG" ]; then
  log "first start: writing config.ini"
  cat > "$CFG" <<INI
[server]
hidden_host          =
port                 = 8080
bind                 = 0.0.0.0
tls_cert_path        =
tls_key_path         =
autocert             = false
templates_parent_dir = /go
static_parent_dir    = /go
pages_parent_dir     = /go
keys_parent_dir      = $DATA
hash_seed            = $(secret HASH_SEED)
gopher_port          = 0

[database]
type     = sqlite3
filename = $DATA/writefreely.db

[app]
site_name          = ${WF_SITE_NAME:-WriteFreely}
site_description   =
host               = $url
theme              = write
editor             =
disable_js         = false
webfonts           = true
landing            =
simple_nav         = false
wf_modesty         = false
chorus             = false
forest             = false
disable_drafts     = false
single_user        = $(yn "${WF_SINGLE_USER:-}" false)
open_registration  = $(yn "${WF_OPEN_REGISTRATION:-}" false)
open_deletion      = false
min_username_len   = 3
max_blogs          = ${WF_MAX_BLOGS:-1}
federation         = $(yn "${WF_FEDERATION:-}" true)
public_stats       = true
monetization       = false
notes_only         = false
private            = $(yn "${WF_PRIVATE:-}" false)
local_timeline     = $(yn "${WF_LOCAL_TIMELINE:-}" false)
user_invites       = ${WF_USER_INVITES:-admin}
default_visibility =
update_checks      = false
disable_password_auth = false

[email]
smtp_host             = ${SMTP_HOST:-}
smtp_port             = ${SMTP_PORT:-587}
smtp_username         = ${SMTP_USERNAME:-}
smtp_password         = ${SMTP_PASSWORD:-}
smtp_enable_start_tls = $(yn "${SMTP_ENABLE_START_TLS:-}" true)
INI
fi

# Every start: the address and the paths this image needs.
awk -v url="$url" -v data="$DATA" '
  /^\[/ { sec = $0 }
  sec == "[app]" && /^host[ \t]*=/ { print "host               = " url; next }
  sec == "[server]" && /^bind[ \t]*=/ { print "bind                 = 0.0.0.0"; next }
  sec == "[server]" && /^port[ \t]*=/ { print "port                 = 8080"; next }
  sec == "[server]" && /^keys_parent_dir[ \t]*=/ { print "keys_parent_dir      = " data; next }
  sec == "[database]" && /^filename[ \t]*=/ { print "filename = " data "/writefreely.db"; next }
  { print }
' "$CFG" > "$CFG.tmp" && cat "$CFG.tmp" > "$CFG" && rm -f "$CFG.tmp"

chown -R daemon:daemon "$DATA"
chmod 600 "$CFG" "$SECRETS"
cd /go
run() { su-exec daemon "$WF" -c "$CFG" "$@"; }

[ -s "$DATA/keys/email.aes256" ] || { log "first start: making keys"; run keys generate; }
if [ ! -s "$DATA/writefreely.db" ]; then
  log "first start: creating the database and the admin account"
  run db init
  run user create --admin "$ADMIN_USER:$ADMIN_PASSWORD"
fi
run db migrate

cred_reset
cred_add URL "$(cred_url "$url")"
cred_add USER "$ADMIN_USER"
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "This is the password from the first start. If you changed it, use yours."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/ &

exec su-exec daemon "$WF" -c "$CFG"
