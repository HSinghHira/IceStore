#!/bin/sh
# IceStore start script for Local Content Share: makes the data folders the
# program expects and starts it. A blank DEFAULT_EXPIRY means "never".
set -eu
mkdir -p /app/data/files /app/data/text /app/data/notepad
[ -n "${DEFAULT_EXPIRY:-}" ] || unset DEFAULT_EXPIRY
cd /app
exec "$@"
