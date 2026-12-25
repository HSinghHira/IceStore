#!/bin/bash
# Runs on every start, inside OpenSearch's files. Upstream's demo security
# setup makes users with passwords everyone knows (kibanaserver/kibanaserver,
# kibanaro, logstash, readall, snapshotrestore, anomalyadmin). Once the REST
# API answers, sign in with the demo admin certificate (the only way to change
# reserved users), give kibanaserver this install's password (Dashboards uses
# it, aio-init passes the same one) and remove the other demo users.
set -u
cd /usr/share/opensearch/config || exit 1
API=https://127.0.0.1:9200/_plugins/_security/api/internalusers
c() { curl -sk --cert kirk.pem --key kirk-key.pem "$@"; }

ok=""
for _ in $(seq 1 120); do
  if c -o /dev/null -w '%{http_code}' "$API/kibanaserver" | grep -q 200; then ok=1; break; fi
  sleep 5
done
if [ -z "$ok" ]; then
  echo "setup: the security API did not answer; trying again on the next start"
  exec sleep infinity
fi

body=$(printf '[{"op":"add","path":"/kibanaserver","value":{"password":"%s","reserved":true,"description":"OpenSearch Dashboards system user"}}]' "$KIBANA_PASSWORD")
if c -X PATCH -H 'Content-Type: application/json' -d "$body" "$API" | grep -q '"OK"'; then
  echo "setup: the Dashboards system user has this install's password"
else
  echo "setup: could not set the Dashboards system user password"
fi
for u in kibanaro logstash readall snapshotrestore anomalyadmin; do
  if c -o /dev/null -w '%{http_code}' "$API/$u" | grep -q 200; then
    c -X DELETE "$API/$u" >/dev/null && echo "setup: removed demo user $u"
  fi
done
exec sleep infinity
