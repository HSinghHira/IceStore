#!/bin/sh
# IceStore start script for vLLM (CPU). Runs once per start, as root.
#
#   VLLM_API_KEY set in the app settings wins; blank means the one in
#   /root/.cache/huggingface/.icestore-secrets.env, made on the first start.
#   VLLM_MODEL blank means Qwen/Qwen2.5-0.5B-Instruct. VLLM_ARGS adds more
#   vllm serve options.
#
# Settings left empty in ZimaOS arrive as empty strings, which count as
# "not set" here. Then upstream's command runs, unchanged.
set -eu

SECRETS=/root/.cache/huggingface/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$(dirname "$SECRETS")"
umask 077
touch "$SECRETS"

# rnd BYTES: random hex. Read from /dev/urandom, so no openssl is needed.
rnd() { head -c "$1" /dev/urandom | od -An -tx1 | tr -d ' \n'; }

# keep NAME BYTES: the value set in the app settings wins; blank means the one
# saved in $SECRETS, made on the first start. Exports NAME.
keep() {
  eval "_v=\${$1:-}"
  if [ -z "$_v" ]; then
    if ! grep -q "^$1=" "$SECRETS"; then
      echo "$1=$(rnd "$2")" >> "$SECRETS"
      log "first start: made $1 (saved in the data folder)"
    fi
    _v=$(secret "$1")
  fi
  eval "$1=\$_v"
  export "$1"
}
umask 022
keep VLLM_API_KEY 24
[ -n "${VLLM_CPU_KVCACHE_SPACE:-}" ] || VLLM_CPU_KVCACHE_SPACE="4"
export VLLM_CPU_KVCACHE_SPACE
[ -n "${VLLM_MODEL:-}" ] || VLLM_MODEL="Qwen/Qwen2.5-0.5B-Instruct"
set -- vllm serve "$VLLM_MODEL" --host 0.0.0.0 --port 8000 ${VLLM_ARGS:-}
log "serving $VLLM_MODEL (downloaded from Hugging Face on the first start)"
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

cred_reset
cred_add API_URL "http://<your ZimaOS IP>:8426/v1"
cred_add API_KEY "$VLLM_API_KEY"
cred_add MODEL "$VLLM_MODEL"
cred_note "Also saved in /DATA/AppData/vllm/cache/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8000/health &

exec "$@"
