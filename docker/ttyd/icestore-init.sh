#!/bin/bash
# IceStore start script for ttyd. Runs as root, then hands over to tini and
# ttyd, as upstream's image does.
#
#   - /root/.icestore/secrets.env: the sign-in password, made on first start.
#     TTYD_PASSWORD set in the app settings wins.
#   - TTYD_USER (default admin) and the password go to ttyd's -c option, so
#     the browser asks for them before it shows the terminal.
#   - TTYD_WRITABLE=false makes the terminal read-only; TTYD_SHELL picks the
#     program; TTYD_OPTIONS adds any other ttyd options.
#   - Every blank variable is dropped, so the default is used.
set -euo pipefail

DATA=${ICESTORE_DATA:-/root/.icestore}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"
# Upstream's image has no openssl: lib.sh's ensure_secret only needs `rand -hex N`.
command -v openssl >/dev/null 2>&1 || openssl() { od -An -tx1 -N"$3" /dev/urandom | tr -d ' \n'; }

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
chmod 700 "$DATA"
chmod 600 "$SECRETS"
ensure_secret PASSWORD 12

user=${TTYD_USER:-admin}
PASSWORD_SET=
if [ -n "${TTYD_PASSWORD:-}" ]; then PASSWORD_SET=1; pass=$TTYD_PASSWORD; else pass=$(secret PASSWORD); fi
[ -n "$pass" ] || { log "could not make the sign-in password"; exit 1; }
case $user$pass in *:*) log "TTYD_USER and TTYD_PASSWORD can't contain a colon"; exit 1 ;; esac

args=(-p 7681 -c "$user:$pass")
case ${TTYD_WRITABLE:-true} in false|0|no) ;; *) args+=(-W) ;; esac
# shellcheck disable=SC2206
[ -z "${TTYD_OPTIONS:-}" ] || args+=($TTYD_OPTIONS)
# shellcheck disable=SC2206
shell=(${TTYD_SHELL:-bash})

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: ttyd ${args[*]/$pass/***} ${shell[*]}"
  exit 0
fi

cd /root
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7183")"
cred_add USER "$user"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in TTYD_PASSWORD)"
else
  cred_add PASSWORD "$pass"
  cred_note "Also saved in /DATA/AppData/ttyd/root/.icestore/secrets.env"
fi
cred_note "This is a root shell inside the ttyd container. Only /root is kept when the app is updated."
/usr/local/lib/icestore/credentials.sh "http://$user:$pass@127.0.0.1:7681/" &

exec /usr/bin/tini -- ttyd "${args[@]}" "${shell[@]}"
