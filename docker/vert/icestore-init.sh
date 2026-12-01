#!/bin/sh
# IceStore start script for VERT + vertd: tidy the settings, then start
# vertd and nginx under supervisord.
set -eu

# ZimaOS passes settings left empty as empty strings. vertd reads these with
# env::var, so an empty one would count as "set": drop them to get vertd's
# defaults (GPU auto-detect with CPU fallback, /dev/dri/renderD128, no size
# limit, any CORS origin).
for v in VERTD_FORCE_GPU VERTD_VAAPI_DEVICE_PATH MAX_UPLOAD_BYTES CORS_ORIGINS; do
  eval "_v=\${$v:-}"
  [ -n "$_v" ] || unset "$v"
done
# nginx sends /vertd/ to vertd on 24153; keep it there.
export PORT=24153

if [ -e /dev/dri ]; then
  echo "[icestore] /dev/dri is passed in: vertd can use the GPU"
else
  echo "[icestore] no /dev/dri: vertd converts video on the CPU (slower)"
fi

exec /usr/bin/supervisord -n -c /etc/supervisor/vert.conf
