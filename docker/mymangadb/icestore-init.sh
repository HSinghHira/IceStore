#!/bin/sh
# IceStore start script for MyMangaDB. Runs as root, once per start:
#   - first start: creates the database (upstream's own start-up code) and
#     replaces the default admin/admin and guest/guest passwords with random
#     ones, saved in /app/data/.icestore-passwords and shown in the
#     CREDENTIALS box. A password you changed in the app is never touched.
#   - The JWT signing key: API_TOKEN from the app settings, else the backend
#     makes one and keeps it in the data folder.
#   - Every blank variable is dropped, so MyMangaDB uses its default.
# Then nginx (port 80) and the backend (127.0.0.1:8000).
set -eu

DATA=/app/data
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done
mkdir -p "$DATA/images"
: "${FRONTEND_URL:=http://localhost}"
export FRONTEND_URL

PW_FILE=$DATA/.icestore-passwords
if [ ! -s "$PW_FILE" ]; then
  ADMIN_PW=$(head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n')
  GUEST_PW=$(head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n')
  export ADMIN_PW GUEST_PW
  cd /app
  python3 - <<'P'
import os
from backend.app.main import initialize_application
from backend.app.database import SessionLocal
from backend.app.repositories.user import UserRepository
from backend.app.core import security
initialize_application()
db = SessionLocal()
try:
    for name, var in (("admin", "ADMIN_PW"), ("guest", "GUEST_PW")):
        user = UserRepository.get_by_username(db, name)
        if user and security.verify_password(name, user.hashed_password):
            UserRepository.update_password(db, user, os.environ[var])
finally:
    db.close()
P
  umask 077
  printf 'admin=%s\nguest=%s\n' "$ADMIN_PW" "$GUEST_PW" > "$PW_FILE"
  umask 022
  log "first start: replaced the default admin and guest passwords"
fi

cred_reset
cred_add URL "http://<your ZimaOS IP>:8451"
cred_add USER admin
cred_add PASSWORD "$(sed -n 's/^admin=//p' "$PW_FILE")"
cred_add "GUEST PASSWORD" "$(sed -n 's/^guest=//p' "$PW_FILE")"
cred_note "Change the passwords in the app after the first sign-in."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:80/ &

nginx
cd /app
exec "$@"
