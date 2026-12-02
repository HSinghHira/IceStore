#!/bin/sh
# IceStore start script for Remark42. Runs as root, once per start:
#
#   - SECRET: one set in the app settings is used and saved; blank means the
#     saved one, or a new one on first start (/srv/var/.icestore-secret).
#   - REMARK_URL: the address websites load Remark42 from. While it still has
#     [ZIMAOS-IP-ADDRESS], localhost is used and the log says so.
#   - Every blank variable is dropped, so Remark42 uses its default.
# Then upstream's /init.sh (time zone, /srv/init.sh, drop to the app user).
set -eu

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  case $v in PATH|HOME) ;; *) unset "$v" ;; esac
done

mkdir -p /srv/var
f=/srv/var/.icestore-secret
if [ -n "${SECRET:-}" ]; then
  (umask 077; printf '%s' "$SECRET" > "$f.tmp" && mv "$f.tmp" "$f")
elif [ ! -s "$f" ]; then
  (umask 077; head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$f.tmp" && mv "$f.tmp" "$f")
  echo "[icestore] first start: made SECRET ($f)"
fi
SECRET=$(cat "$f")
[ -n "$SECRET" ] || { echo "[icestore] could not make SECRET"; exit 1; }
export SECRET

REMARK_URL=${REMARK_URL:-http://[ZIMAOS-IP-ADDRESS]:7073}
case $REMARK_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    echo "[icestore] REMARK_URL is still $REMARK_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP (or use your domain) in the app settings. Until then comments only load at http://localhost:7073."
    REMARK_URL=$(printf '%s' "$REMARK_URL" | sed 's/\[ZIMAOS-IP-ADDRESS\]/localhost/') ;;
esac
export REMARK_URL

exec /init.sh "$@"
