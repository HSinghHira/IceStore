#!/bin/sh
# IceStore start script for Plumio. Runs as root, once per start: makes
# JWT_SECRET (signs sign-ins) and ENCRYPTION_KEY (encrypts documents when
# ENABLE_ENCRYPTION=true) on the first start, keeps them in
# /data/icestore-secrets.env, and hands over to upstream's start script.
# Values you set yourself win. Never change ENCRYPTION_KEY once encrypted
# documents exist: they can't be read without it.
set -eu

SECRETS=/data/icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p /data/documents
(umask 077; touch "$SECRETS")

ensure_b64 JWT_SECRET_GEN 32
ensure_secret ENCRYPTION_KEY_GEN 32
[ -n "${JWT_SECRET:-}" ] || JWT_SECRET=$(secret JWT_SECRET_GEN)
[ -n "${ENCRYPTION_KEY:-}" ] || ENCRYPTION_KEY=$(secret ENCRYPTION_KEY_GEN)
[ -n "$JWT_SECRET" ] && [ -n "$ENCRYPTION_KEY" ] || { log "could not make the secrets"; exit 1; }
export JWT_SECRET ENCRYPTION_KEY

cd /app
exec "$@"
