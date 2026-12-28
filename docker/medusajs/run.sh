#!/bin/bash
# Runs as the user node, started by medusajs-svc once PostgreSQL is up:
# migrations on every start; on the first start (marker from icestore-init)
# the demo store (upstream's seed script) and the first admin user. Then the
# Medusa server on 9000.
set -euo pipefail
export HOME=/home/node MEDUSA_DISABLE_TELEMETRY=true
cd /srv/medusa/.medusa/server
npx medusa db:migrate
if [ -f /data/state/new-store ]; then
  echo "[medusajs] first start: adding the demo store and the admin user"
  npx medusa exec ./src/scripts/seed.js || echo "[medusajs] the demo store could not be added; the store starts empty"
  npx medusa user -e "$ADMIN_EMAIL" -p "$ADMIN_PASSWORD"
  rm -f /data/state/new-store
fi
exec npm run start
