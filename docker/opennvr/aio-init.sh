#!/bin/bash
# First thing that runs in the container. Makes secrets, writes each
# service's environment and config, prepares the database, then hands over
# to supervisord.
set -euo pipefail

DATA=${AIO_DATA:-/data}
ROOTFS=${AIO_ROOTFS:-/opt/rootfs}
META=${AIO_META:-/opt/meta}
RUN=${AIO_RUN:-/run/aio}
HOSTS=${AIO_HOSTS:-/etc/hosts}
NGINX_TPL=${AIO_NGINX_TPL:-/etc/nginx/aio.conf.tpl}
NGINX_OUT=${AIO_NGINX_OUT:-/etc/nginx/aio.conf}
WEIGHTS_SRC=${AIO_WEIGHTS:-/opt/opennvr/weights}
GATEWAY_PORT=8080

# Shared IceStore helpers (docker/_common/lib.sh): log, ensure_secret, secret,
# cred_add, prep_chroots, pg_*.
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

# ---- public address ----
# The web app follows the browser's address (stream URLs are rebased to the
# page's own origin, and the player offers the address-bar host to WebRTC on
# the ICE port), so localhost is fine. PUBLIC_URL is the address in the
# banner and in emailed links, and its host is offered to WebRTC too.
PUBLIC_URL=${PUBLIC_URL:-http://localhost:7288}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
hostport=${PUBLIC_URL#*://}
hostport=${hostport%%/*}
PUBLIC_HOST=${hostport%:*}
PUBLIC_HOST=${PUBLIC_HOST#[}
PUBLIC_HOST=${PUBLIC_HOST%]}
PUBLIC_PORT=""
case $hostport in *:*) PUBLIC_PORT=${hostport##*:} ;; esac

# The WebRTC media port. Published with the same number outside, because
# MediaMTX tells browsers which port to use.
WEBRTC_ICE_PORT=7289

# ---- one folder per stateful service under /data ----
STATE=$DATA/state
mkdir -p "$STATE/overrides" "$DATA/postgres" "$DATA/recordings" "$DATA/nats-auth" \
  "$DATA/weights" "$DATA/detect-models" \
  "$DATA/core/keys" "$DATA/core/kai-c-state" "$DATA/core/plugin-keys" "$DATA/core/frames" \
  "$STATE/mediamtx-certs"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

# ---- secrets: made once, kept in /data/state/secrets.env forever ----
# The same five upstream's scripts/generate-secrets.sh makes, in the same
# formats. CREDENTIAL_ENCRYPTION_KEY encrypts the saved camera passwords and
# must never change once cameras are added.
ensure_secret PG_PASSWORD 16
ensure_secret SECRET_KEY 32
ensure_secret INTERNAL_API_KEY 16
ensure_secret MEDIAMTX_SECRET 32
ensure_secret ADMIN_PASSWORD 12
if ! grep -q '^CREDENTIAL_ENCRYPTION_KEY=' "$SECRETS"; then
  echo "CREDENTIAL_ENCRYPTION_KEY=$(openssl rand 32 | openssl base64 -A | tr '+/' '-_')" >> "$SECRETS"
fi
PG_PASSWORD=$(secret PG_PASSWORD)
INTERNAL_API_KEY=$(secret INTERNAL_API_KEY)
MEDIAMTX_SECRET=$(secret MEDIAMTX_SECRET)

# ADMIN_PASSWORD from the app settings wins over the made one. OpenNVR uses
# it only when it first makes the admin account.
ADMIN_USERNAME=${ADMIN_USERNAME:-admin}
ADMIN_PW=${ADMIN_PASSWORD:-$(secret ADMIN_PASSWORD)}

# ---- CREDENTIALS banner, printed on every boot once the app answers ----
cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add USERNAME "$ADMIN_USERNAME"
cred_add PASSWORD "$ADMIN_PW"
cred_note "This password is set when the admin account is first made. Once you change it in OpenNVR, yours is kept."
cred_note "On the first sign-in OpenNVR asks you to set up two-step sign-in with an authenticator app."

# ---- hostnames from upstream's docker-compose, all pointed at 127.0.0.1 ----
if ! grep -qw 'opennvr-core' "$HOSTS"; then
  echo "127.0.0.1 db mediamtx nats nats-apps yolov8-adapter detect-pipeline opennvr-core opennvr_core" >> "$HOSTS"
fi

# ---- the default detection model (upstream's yolov8-weights-init) ----
# Copied once into /data/weights, where you can also put your own models.
if [ -d "$WEIGHTS_SRC" ]; then
  for w in "$WEIGHTS_SRC"/*.onnx; do
    [ -f "$w" ] || continue
    [ -s "$DATA/weights/$(basename "$w")" ] || cp "$w" "$DATA/weights/"
  done
fi

# ---- chroot services: the generic part is prep_chroots (lib.sh) ----
# bindm <data folder> <path inside the chroot>
bindm() {
  mkdir -p "$2"
  mountpoint -q "$2" || mount --bind "$1" "$2" 2>/dev/null \
    || log "warning: could not mount $1 at $2"
  return 0
}
chroot_extra() {
  local d=$1 name=$2
  case $name in
    core)
      # Same volumes as upstream's opennvr-core service.
      bindm "$DATA/recordings" "$d/app/recordings"
      bindm "$DATA/core/keys" "$d/app/keys"
      bindm "$DATA/core/kai-c-state" "$d/app/kai-c-state"
      bindm "$DATA/core/plugin-keys" "$d/app/plugin-keys"
      bindm "$DATA/core/frames" "$d/app/AI-adapters/AIAdapters/frames"
      bindm "$DATA/nats-auth" "$d/var/lib/opennvr/nats"
      ;;
    detect)
      bindm "$DATA/weights" "$d/app/model_weights"
      bindm "$DATA/detect-models" "$d/app/models"
      ;;
    yolo)
      bindm "$DATA/weights" "$d/app/model_weights"
      ;;
  esac
  return 0
}
prep_chroots

# Folders the core image's entrypoint and MediaMTX (both uid 1000) write to.
chown 1000:1000 "$DATA/recordings" "$DATA/nats-auth" "$STATE/mediamtx-certs" 2>/dev/null || true
chown -R 1000:1000 "$DATA/core" 2>/dev/null || true

# ---- MediaMTX's own certificate (upstream's mediamtx-certs-init) ----
# HLS, WebRTC signalling and RTSPS use it inside the container; browsers only
# see the gateway.
if [ ! -s "$STATE/mediamtx-certs/server.crt" ] || [ ! -s "$STATE/mediamtx-certs/server.key" ]; then
  log "first start: making the MediaMTX certificate"
  san="DNS:localhost,DNS:mediamtx,IP:127.0.0.1,IP:::1"
  [[ $PUBLIC_HOST =~ ^[0-9.]+$ ]] && san="$san,IP:$PUBLIC_HOST"
  openssl req -x509 -newkey rsa:2048 -nodes -days 3650 \
    -keyout "$STATE/mediamtx-certs/server.key" -out "$STATE/mediamtx-certs/server.crt" \
    -subj "/CN=opennvr-mediamtx" -addext "subjectAltName=$san" \
    -addext "basicConstraints=critical,CA:FALSE" \
    -addext "keyUsage=critical,digitalSignature,keyEncipherment" \
    -addext "extendedKeyUsage=serverAuth" 2>/dev/null
fi
chown 1000:1000 "$STATE/mediamtx-certs/server.key" "$STATE/mediamtx-certs/server.crt" 2>/dev/null || true
chmod 0600 "$STATE/mediamtx-certs/server.key" 2>/dev/null || true
chmod 0644 "$STATE/mediamtx-certs/server.crt" 2>/dev/null || true

# ---- gateway: also listen on the PUBLIC_URL port, so calls to PUBLIC_URL
# ---- from inside the container reach it ----
EXTRA_LISTEN=""
# Every port any service listens on inside the container.
INTERNAL_PORTS=" 5432 4222 4223 7422 8222 8223 8000 8100 9002 9109 8554 8322 8888 8889 9996 9997 8010 8011 8004 8005 $WEBRTC_ICE_PORT "
if [[ $PUBLIC_PORT =~ ^[0-9]+$ ]] && [ "$PUBLIC_PORT" != "$GATEWAY_PORT" ]; then
  case "$INTERNAL_PORTS" in
    *" $PUBLIC_PORT "*) log "PUBLIC_URL port $PUBLIC_PORT is used inside the container; internal calls to $PUBLIC_URL may fail" ;;
    *) EXTRA_LISTEN="listen $PUBLIC_PORT;"
       log "also listening on $PUBLIC_PORT inside the container so services can reach $PUBLIC_URL" ;;
  esac
fi
sed -e "s/@GATEWAY_PORT@/$GATEWAY_PORT/g" -e "s/@EXTRA_LISTEN@/$EXTRA_LISTEN/g" "$NGINX_TPL" > "$NGINX_OUT"

# ---- one env file per service: /run/aio/<service>.env ----
mkdir -p "$RUN"
umask 077
write_env() { local svc=$1; shift; printf '%s\n' "$@" > "$RUN/$svc.env"; }
pass_env() { env | grep -E "^($2)=." >> "$RUN/$1.env" || true; }
TZV="TZ=${TZ:-UTC}"

# ICE host candidates: the address in PUBLIC_URL when it is a real one.
# Settings, WebRTC in OpenNVR can add more (a public IP or a domain).
WEBRTC_HOSTS=${MEDIAMTX_WEBRTC_HOSTS:-}
if [ -z "$WEBRTC_HOSTS" ]; then
  case $PUBLIC_HOST in
    localhost|127.0.0.1|::1) WEBRTC_HOSTS=127.0.0.1 ;;
    *) WEBRTC_HOSTS=$PUBLIC_HOST ;;
  esac
fi

# nats: the platform event bus (upstream's nats/nats.conf). The key is
# quoted: a key that starts with a digit would otherwise parse as a number.
cat > "$RUN/nats.conf" <<EOF
server_name: opennvr-nats
listen: 127.0.0.1:4222
http: 127.0.0.1:8222
authorization {
  token: "$INTERNAL_API_KEY"
}
leafnodes {
  listen: 127.0.0.1:7422
  authorization {
    user: opennvr-apps-bus
    password: "$INTERNAL_API_KEY"
  }
}
EOF

# natsapps: the apps bus (upstream's nats/apps.conf), on 4223. Core writes
# users.conf next to it; run-svc reloads the server when that file changes.
cat > "$DATA/nats-auth/apps.conf" <<EOF
server_name: opennvr-nats-apps
listen: 127.0.0.1:4223
http: 127.0.0.1:8223
include "users.conf"
leafnodes {
  remotes: [
    { url: "nats://opennvr-apps-bus:${INTERNAL_API_KEY}@127.0.0.1:7422" }
  ]
}
EOF
chmod 600 "$DATA/nats-auth/apps.conf"
if [ ! -s "$DATA/nats-auth/users.conf" ]; then
  cat > "$DATA/nats-auth/users.conf" <<'EOF'
authorization {
  users: [
    { user: "_no_apps_yet", password: "$2b$10$AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA", permissions: { publish: { deny: [">"] }, subscribe: { deny: [">"] } } }
  ]
}
EOF
fi
chown 1000:1000 "$DATA/nats-auth/users.conf" 2>/dev/null || true
write_env nats "$TZV"
write_env natsapps "$TZV"

# mediamtx: upstream's mediamtx service environment.
write_env mediamtx "$TZV" \
  "MEDIAMTX_SECRET=$MEDIAMTX_SECRET" \
  "BACKEND_HOST=127.0.0.1" \
  "BACKEND_PORT=8000" \
  "MTX_AUTHJWTJWKS=http://127.0.0.1:8000/.well-known/jwks.json" \
  "MTX_WEBRTCADDITIONALHOSTS=$WEBRTC_HOSTS" \
  "MTX_WEBRTCLOCALUDPADDRESS=:$WEBRTC_ICE_PORT" \
  "MTX_WEBRTCLOCALTCPADDRESS=:$WEBRTC_ICE_PORT"

# yolo: upstream's yolov8-adapter service.
write_env yolo "$TZV" \
  "OPENNVR_ADAPTER_TOKEN=$INTERNAL_API_KEY" \
  "MODEL_WEIGHTS_DIR=/app/model_weights" \
  "YOLOV8_WEIGHTS_FILE=yolo26n.onnx"

# core: upstream's opennvr-core service, with every service on 127.0.0.1.
# Browser-facing MediaMTX addresses go through the gateway on PUBLIC_URL.
write_env core "$TZV" \
  "DATABASE_URL=postgresql://opennvr_user:${PG_PASSWORD}@127.0.0.1:5432/opennvr_db" \
  "MEDIAMTX_BASE_URL=http://127.0.0.1:8889" \
  "MEDIAMTX_ADMIN_API=http://127.0.0.1:9997/v3" \
  "MEDIAMTX_HLS_URL=http://127.0.0.1:8888" \
  "MEDIAMTX_RTSP_URL=rtsp://127.0.0.1:8554" \
  "MEDIAMTX_RTSPS_URL=rtsps://127.0.0.1:8322" \
  "MEDIAMTX_PLAYBACK_URL=http://127.0.0.1:9996" \
  "MEDIAMTX_EXTERNAL_BASE_URL=$PUBLIC_URL/webrtc" \
  "MEDIAMTX_EXTERNAL_HLS_URL=$PUBLIC_URL/hls" \
  "MEDIAMTX_EXTERNAL_PLAYBACK_URL=$PUBLIC_URL/playback" \
  "MEDIAMTX_EXTERNAL_RTSPS_URL=rtsps://localhost:8322" \
  "MEDIAMTX_WEBRTC_HOSTS=$WEBRTC_HOSTS" \
  "WEBRTC_ICE_PORT=$WEBRTC_ICE_PORT" \
  "WEBRTC_SINGLE_PORT=off" \
  "DETECT_PIPELINE_METRICS_URL=http://127.0.0.1:9109" \
  "CORS_ORIGINS=${CORS_ORIGINS:-$PUBLIC_URL}" \
  "PUBLIC_HOSTNAME=${PUBLIC_HOSTNAME:-}" \
  "KAI_C_URL=http://127.0.0.1:8100" \
  "KAI_C_STATE_DIR=/app/kai-c-state" \
  "KAI_C_INFER_TIMEOUT_S=${KAI_C_INFER_TIMEOUT_S:-90}" \
  "KAI_C_PLATE_MIN_DETECTION_CONFIDENCE=${OPENNVR_PLATE_MIN_DETECTION_CONFIDENCE:-}" \
  "KAI_C_PLATE_REQUIRE_LOCALISATION=${OPENNVR_PLATE_REQUIRE_LOCALISATION:-}" \
  "RECORDINGS_HOST_BASE=/data/recordings" \
  "RECORDINGS_CONTAINER_BASE=/app/recordings" \
  "RECORDINGS_BASE_PATH=/app/recordings" \
  "DEFAULT_ADMIN_USERNAME=$ADMIN_USERNAME" \
  "DEFAULT_ADMIN_PASSWORD=$ADMIN_PW" \
  "DEFAULT_ADMIN_EMAIL=${ADMIN_EMAIL:-admin@opennvr.local}" \
  "DEFAULT_ADMIN_FIRST_NAME=System" \
  "DEFAULT_ADMIN_LAST_NAME=Administrator" \
  "SECRET_KEY=$(secret SECRET_KEY)" \
  "CREDENTIAL_ENCRYPTION_KEY=$(secret CREDENTIAL_ENCRYPTION_KEY)" \
  "INTERNAL_API_KEY=$INTERNAL_API_KEY" \
  "MEDIAMTX_SECRET=$MEDIAMTX_SECRET" \
  "OPENNVR_ADAPTER_CONTRACT=governed" \
  "ADAPTER_URL=http://127.0.0.1:9002" \
  "AI_SOVEREIGNTY=${AI_SOVEREIGNTY:-local_only}" \
  "INFERENCE_USE_MEDIAMTX_TAP=true" \
  "INFERENCE_TAP_STREAM=${INFERENCE_TAP_STREAM:-auto}" \
  "DETECT_HWACCEL=cpu" \
  "MEDIAMTX_STREAM_PREFIX=cam-" \
  "TRUSTED_PROXY_CIDRS=127.0.0.1/32,::1/128" \
  "INTERNAL_SERVICE_CIDRS=127.0.0.1/32,::1/128" \
  "NATS_URL=nats://127.0.0.1:4222" \
  "NATS_APPS_URL=nats://127.0.0.1:4223" \
  "NATS_USERS_CONF=/var/lib/opennvr/nats/users.conf" \
  "WORKFLOWS_LLM_MODEL=${WORKFLOWS_LLM_MODEL:-qwen3-vl:2b-instruct}" \
  "FRAMES_DIR=/app/AI-adapters/AIAdapters/frames" \
  "HOST=0.0.0.0" \
  "DEBUG=${OPENNVR_DEBUG:-False}" \
  "LOG_LEVEL=${LOG_LEVEL:-INFO}"

# detect: upstream's detect-pipeline service. Its other DETECT_* settings
# keep their built-in defaults unless you set them (pass_env below).
write_env detect "$TZV" \
  "DETECT_PIPELINE_ENABLED=${DETECT_PIPELINE_ENABLED:-true}" \
  "OPENNVR_INTERNAL_URL=http://127.0.0.1:8000" \
  "INTERNAL_API_KEY=$INTERNAL_API_KEY" \
  "NATS_URL=nats://127.0.0.1:4222" \
  "DETECT_WEIGHTS_DIR=/app/model_weights" \
  "DETECT_MODELS_DIR=/app/models" \
  "DETECT_DETECTOR=onnx" \
  "DETECT_ONNX_MODEL=/app/model_weights/yolo26n.onnx" \
  "DETECT_HWACCEL=cpu" \
  "DETECT_METRICS_PORT=9109" \
  "DETECT_FPS=${DETECT_FPS:-2}" \
  "DETECT_LABELS=${DETECT_LABELS:-person,car,truck,bus,motorcycle,bicycle,cat,dog}" \
  "DETECT_CONF=${DETECT_CONF:-0.4}" \
  "DETECT_DECODE_THREADS=${DETECT_DECODE_THREADS:-2}" \
  "DETECT_GATE_MODE=${DETECT_GATE_MODE:-shadow}" \
  "DETECT_FACE_KAIC_URL=http://127.0.0.1:8100" \
  "OMP_NUM_THREADS=${DETECT_CV_THREADS:-2}"

# ---- settings: the README variables: list (Apps/opennvr/) ----
# Each service reads these by its own name; blank ones are skipped, so they
# mean "default".
pass_env core 'EVENTS_[A-Z0-9_]+|ALERTS_INBOX_RETENTION_DAYS|SEARCH_[A-Z0-9_]+|OPENNVR_PLATE_[A-Z0-9_]+'
pass_env core 'WORKFLOWS_LLM_URL|CAMERA_EXTRA_INTERNAL_CIDRS|ALL_CAMERAS_APPS|APPS_INSTALL_ENABLED'
pass_env detect 'DETECT_(PROFILE|ONNX_INPUT|ONNX_LABELS|STATIONARY_INTERVAL|MAX_REGIONS|MAX_TRACKS|TRACK_TTL|MIN_SPAWN_SCORE|TRACK_MOTION|SKIP_UNASSIGNED|CV_THREADS)'
pass_env detect 'DETECT_(MOTION|EVIDENCE|PLATE|SCENE|GATE|DECODE|DISPATCH|BESTFRAME|NMS|VISITS|START|RTSP|SUB|CROP|BEST)_[A-Z0-9_]+'

# Files in /data/state/overrides/<service>.env are appended last, so users can
# change any service setting without rebuilding the image.
for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

# ---- built-in data folders and first-start database ----
pg_setup /usr/lib/postgresql/15/bin

if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql \
    -c "CREATE ROLE opennvr_user LOGIN PASSWORD '${PG_PASSWORD}';" \
    -c "CREATE DATABASE opennvr_db OWNER opennvr_user;"
  pg_stop_local
  log "first start: database ready"
fi

exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
