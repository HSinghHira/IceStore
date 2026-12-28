#!/bin/sh
# IceStore start script for Outline Server. Runs as root, once per start, and
# does what upstream's install_server.sh does:
#   - /data/persisted-state: the server's state (access keys, settings).
#   - /data/persisted-state/shadowbox-selfsigned.{crt,key} and the API prefix
#     in /data/.icestore-secrets.env: made on the first start.
#   - shadowbox_server_config.json: hostname, the access-key port and
#     SB_DEFAULT_SERVER_NAME, written
#     on the first start (Outline Manager changes them later).
#   - SB_API_PORT and the access-key port are fixed (8467 and 8468), so they
#     match the ports published on the host.
# Prints the apiUrl/certSha256 line to paste into Outline Manager, then runs
# upstream's /cmd.sh.
set -eu

STATE=/data/persisted-state
SECRETS=/data/.icestore-secrets.env
mkdir -p "$STATE"
umask 077
touch "$SECRETS"

safe_base64() { base64 | tr '/+' '_-' | tr -d '=\n'; }
grep -q '^SB_API_PREFIX=' "$SECRETS" || echo "SB_API_PREFIX=$(head -c 16 /dev/urandom | safe_base64)" >> "$SECRETS"
SB_API_PREFIX=$(sed -n 's/^SB_API_PREFIX=//p' "$SECRETS")

[ -n "${SB_PUBLIC_IP:-}" ] || SB_PUBLIC_IP=$(wget -qO- -T 10 https://ipinfo.io/ip 2>/dev/null || true)
[ -n "$SB_PUBLIC_IP" ] || { echo "[icestore] set SB_PUBLIC_IP: the public IP address could not be found"; exit 1; }
[ -n "${SB_METRICS_URL:-}" ] || unset SB_METRICS_URL

CRT=$STATE/shadowbox-selfsigned.crt
KEY=$STATE/shadowbox-selfsigned.key
if [ ! -s "$CRT" ] || [ ! -s "$KEY" ]; then
  echo "[icestore] first start: making the management API certificate"
  openssl req -x509 -nodes -days 36500 -newkey rsa:4096 -subj "/CN=$SB_PUBLIC_IP" \
    -keyout "$KEY" -out "$CRT" >/dev/null 2>&1
fi
if [ ! -s "$STATE/shadowbox_server_config.json" ]; then
  name=$(printf '%s' "${SB_DEFAULT_SERVER_NAME:-}" | sed 's/[\\"]/\\&/g')
  if [ -n "$name" ]; then
    printf '{"portForNewAccessKeys": 8468, "hostname": "%s", "name": "%s"}\n' "$SB_PUBLIC_IP" "$name" > "$STATE/shadowbox_server_config.json"
  else
    printf '{"portForNewAccessKeys": 8468, "hostname": "%s"}\n' "$SB_PUBLIC_IP" > "$STATE/shadowbox_server_config.json"
  fi
fi
umask 0007

SHA=$(openssl x509 -in "$CRT" -noout -sha256 -fingerprint | sed 's/.*=//' | tr -d ':')
SB_STATE_DIR=$STATE
SB_API_PORT=8467
SB_CERTIFICATE_FILE=$CRT
SB_PRIVATE_KEY_FILE=$KEY
export SB_PUBLIC_IP SB_STATE_DIR SB_API_PORT SB_API_PREFIX SB_CERTIFICATE_FILE SB_PRIVATE_KEY_FILE

echo "############################################"
echo "############### CREDENTIALS ################"
echo "############################################"
echo "# Paste this into Outline Manager (Set up Outline anywhere, step 2):"
echo "# {\"apiUrl\":\"https://$SB_PUBLIC_IP:8467/$SB_API_PREFIX\",\"certSha256\":\"$SHA\"}"
echo "# Forward TCP 8467 and TCP+UDP 8468 on your router to this ZimaOS."
echo "############################################"
exec "$@"
