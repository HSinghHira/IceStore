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

# ---- https certificate: /certs/cert.pem + /certs/key.pem ----
# VERT needs https for its in-browser converters (see nginx.conf). Your own
# certificate wins: put cert.pem (full chain) and key.pem in the certs folder
# and restart. Otherwise a self-signed one is made here, per install, valid
# for 10 years, for localhost plus every name/IP in CERT_HOSTS. It is made
# again when CERT_HOSTS changes, unless cert.pem was replaced by your own.
CERTS=/certs
mkdir -p "$CERTS"
hosts="localhost,127.0.0.1,${CERT_HOSTS:-}"
san=""
old_ifs=$IFS; IFS=', '
for h in $hosts; do
  [ -n "$h" ] || continue
  case "$h" in
    *[!0-9.]*) case "$h" in *:*) entry="IP:$h" ;; *) entry="DNS:$h" ;; esac ;;
    *)         entry="IP:$h" ;;
  esac
  case ",$san," in *",$entry,"*) ;; *) san="${san:+$san,}$entry" ;; esac
done
IFS=$old_ifs
mine=$CERTS/.icestore-made
certsum() { sha256sum "$CERTS/cert.pem" 2>/dev/null | cut -d' ' -f1; }
# A cert.pem that is not the one we made is yours: never touch it.
if [ -f "$mine" ] && [ "$(sed -n 2p "$mine")" != "$(certsum)" ]; then
  rm -f "$mine"
fi
if [ ! -s "$CERTS/cert.pem" ] || [ ! -s "$CERTS/key.pem" ]    || { [ -f "$mine" ] && [ "$(sed -n 1p "$mine")" != "$san" ]; }; then
  echo "[icestore] making a self-signed https certificate for: $san"
  tmp=$(mktemp -d)
  if openssl req -x509 -newkey rsa:2048 -nodes -days 3650 -sha256        -subj "/CN=VERT (IceStore)" -addext "subjectAltName=$san"        -keyout "$tmp/key.pem" -out "$tmp/cert.pem" 2>/dev/null; then
    mv "$tmp/key.pem" "$CERTS/key.pem"
    mv "$tmp/cert.pem" "$CERTS/cert.pem"
    chmod 600 "$CERTS/key.pem"
    printf '%s
%s
' "$san" "$(certsum)" > "$mine"
  else
    echo "[icestore] WARNING: could not make a certificate; https will not start"
  fi
  rm -rf "$tmp"
fi
echo "[icestore] https is on the app's https port with $CERTS/cert.pem."
echo "[icestore] A self-signed certificate shows a browser warning once:"
echo "[icestore] choose Advanced > Proceed. VERT's in-browser converters need https."

if [ -e /dev/dri ]; then
  echo "[icestore] /dev/dri is passed in: vertd can use the GPU"
else
  echo "[icestore] no /dev/dri: vertd converts video on the CPU (slower)"
fi

exec /usr/bin/supervisord -n -c /etc/supervisor/vert.conf
