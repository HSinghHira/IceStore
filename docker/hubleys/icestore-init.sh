#!/bin/sh
# IceStore start script for Hubleys. Upstream makes /data/config.yml and its
# folders itself on the first start, so this only makes sure /data exists
# and then runs upstream's own command.
set -eu
mkdir -p /data
cd /app
exec docker-entrypoint.sh "$@"
