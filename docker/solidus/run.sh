#!/bin/bash
# Runs the Solidus store (as the solidus user, from svc.sh): migrations on
# every start; on the first start Solidus's seed data (countries, zones,
# roles and the admin user from ADMIN_EMAIL / ADMIN_PASSWORD) and, unless
# SOLIDUS_SAMPLE_DATA=false, the sample store with products.
set -euo pipefail
cd /srv/store
export RAILS_ENV=production RAILS_LOG_TO_STDOUT=1 RAILS_SERVE_STATIC_FILES=1 HOME=/srv/store/tmp

bin/rails db:prepare
if [ -f /data/state/new-store ]; then
  echo "[solidus] first start: loading the seed data and the admin user"
  bin/rails db:seed
  if [ "${SOLIDUS_SAMPLE_DATA:-true}" = "true" ]; then
    echo "[solidus] first start: loading the sample products"
    bin/rails spree_sample:load >/dev/null
  fi
  rm -f /data/state/new-store
fi

exec bin/rails server -b 0.0.0.0 -p 3000
