#!/bin/sh
# IceStore start script for Downtify. Downtify makes its first admin itself,
# admin / downtify, on the first start. This script only lists that login in
# the CREDENTIALS box (which IceDash reads), then runs upstream's command.
#
#   - The admin still has the first-start password (or the database is not
#     made yet): the box shows admin / downtify.
#   - The password was changed in Downtify: the box says so and shows no
#     password, since only the person knows the new one.
#   - DOWNTIFY_DISABLE_AUTH=true: the box says there is no sign-in.
set -eu

DATA=${DATABASE_DIR:-/data}
AUTH_DB=$DATA/downtify_auth.db
PORT=${DOWNTIFY_PORT:-8000}

# Prints "default" while admin keeps the first-start password, "changed" when
# it was changed, "unknown" when it can't tell (PostgreSQL, unreadable file).
admin_password_state() {
  if [ -n "${DATABASE_URL:-}${POSTGRES_HOST:-}" ]; then echo unknown; return 0; fi
  [ -s "$AUTH_DB" ] || { echo default; return 0; }
  python - "$AUTH_DB" <<'PY' 2>/dev/null || echo unknown
import sqlite3, sys
con = sqlite3.connect(f"file:{sys.argv[1]}?mode=ro", uri=True)
row = con.execute(
    "SELECT default_password FROM users WHERE lower(username) = 'admin'"
).fetchone()
print("unknown" if row is None else ("default" if row[0] else "changed"))
PY
}

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7316"

case "$(printf '%s' "${DOWNTIFY_DISABLE_AUTH:-}" | tr '[:upper:]' '[:lower:]')" in
  1|true|yes|on)
    cred_note "Sign-in is off (DOWNTIFY_DISABLE_AUTH), so Downtify opens with no login."
    ;;
  *)
    cred_add USERNAME admin
    case "$(admin_password_state)" in
      default)
        cred_add PASSWORD downtify
        cred_note "Change this password in Downtify: Settings, then General."
        ;;
      changed)
        cred_note "The admin password was changed in Downtify; use the one you set."
        ;;
      *)
        cred_note "First-start password: downtify, unless you changed it in Settings, then General."
        ;;
    esac
    ;;
esac

# Prints the box once Downtify answers (the image has busybox wget).
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:${PORT}/api/health" &

exec "$@"
