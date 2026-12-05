#!/bin/sh
# IceStore start script for jotty·page (Alpine, runs as root):
# give the data, config and cache folders to PUID:PGID (default 1000:1000)
# when they are not already theirs, then run upstream's entrypoint, which
# drops to that user. Blank settings from ZimaOS are dropped first, so
# upstream's defaults apply.
set -eu

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

if [ "$(id -u)" = 0 ]; then
  uid=${PUID:-1000}
  gid=${PGID:-1000}
  # upstream asks for these to exist before the first start
  mkdir -p /app/data/users /app/data/checklists /app/data/notes /app/data/sharing /app/data/encryption
  for d in /app/data /app/config /app/.next/cache; do
    mkdir -p "$d"
    if [ "$(stat -c %u "$d")" != "$uid" ] || [ "$(stat -c %g "$d")" != "$gid" ]; then
      chown -R "$uid:$gid" "$d"
      echo "[icestore] gave $d to $uid:$gid"
    fi
  done
fi

exec /usr/local/bin/docker-entrypoint.sh "$@"
