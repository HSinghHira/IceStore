#!/bin/sh
# IceStore start script for Part-DB. Makes this install's APP_SECRET and
# the first admin password (INITIAL_ADMIN_PW, used only when the database
# is first made) once and keeps them in var/db, then runs upstream's
# entrypoint with DB_AUTOMIGRATE on.
#   - A value set in the app settings is used and saved.
#   - Blank, missing or CHANGE_ME: the saved one is used, or a new one is made.
set -eu

DIR=/var/www/html/var/db
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

# ZimaOS passes settings left empty as empty strings; Symfony would use
# them as they are, so drop them and let Part-DB's defaults apply.
for v in $(env | sed -n 's/^\([A-Z][A-Z0-9_]*\)=$/\1/p'); do
  case $v in
    PATH|HOME) ;;
    *) unset "$v" ;;
  esac
done

mkdir -p "$DIR"
# make_secret NAME BYTES: NAME from the app settings, the saved file, or new.
make_secret() {
  _f="$DIR/.icestore-$(echo "$1" | tr 'A-Z_' 'a-z-')"
  eval "_v=\${$1:-}"
  [ "$_v" = "CHANGE_ME" ] && _v=
  ( umask 077
    if [ -n "$_v" ]; then
      printf '%s' "$_v" > "$_f.tmp" && mv "$_f.tmp" "$_f"
    elif [ ! -s "$_f" ]; then
      head -c "$2" /dev/urandom | od -An -tx1 | tr -d ' \n' > "$_f.tmp" && mv "$_f.tmp" "$_f"
      log "first start: made $1 ($_f)"
    fi )
  eval "$1=\$(cat \"\$_f\")"
  export "$1"
}
make_secret APP_SECRET 32
make_secret INITIAL_ADMIN_PW 8

export DATABASE_URL="${DATABASE_URL:-sqlite:///%kernel.project_dir%/var/db/app.db}"
export DB_AUTOMIGRATE="${DB_AUTOMIGRATE:-true}"
# Upstream recommends this for new SQLite databases; every IceStore install starts new.
export DATABASE_SQLITE_ENFORCE_FOREIGN_KEYS="${DATABASE_SQLITE_ENFORCE_FOREIGN_KEYS:-1}"

cred_reset
cred_add "URL" "http://<your ZimaOS IP>:7019"
cred_add "USER" "admin"
cred_add "PASSWORD" "$INITIAL_ADMIN_PW"
cred_note "The password is set when the database is first made. If you changed it in Part-DB, use yours."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:80/ &

exec "$@"
