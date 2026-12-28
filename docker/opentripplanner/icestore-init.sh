#!/bin/sh
# IceStore start script for OpenTripPlanner. Runs once per start, as root.
#
#   Delete graph.obj in the data folder to build the graph again after adding
#   or changing files.
#
# Settings left empty in ZimaOS arrive as empty strings, which count as
# "not set" here. Then upstream's command runs, unchanged.
set -eu

SECRETS=/var/opentripplanner/.icestore-secrets.env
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
[ -n "${JAVA_OPTS:-}" ] || JAVA_OPTS="-Xmx2G"
export JAVA_OPTS
D=/var/opentripplanner
has_data() {
  for f in "$D"/*.pbf "$D"/*.zip; do [ -e "$f" ] && return 0; done
  return 1
}
if [ ! -s "$D/graph.obj" ]; then
  while ! has_data; do
    log "no map data yet: put an OpenStreetMap .osm.pbf file (and GTFS .zip timetables) in /DATA/AppData/opentripplanner/data with the Files app. Checking again in 60 seconds."
    sleep 60
  done
  log "building the street and transit graph from the files in the data folder (this can take a while)"
  /docker-entrypoint.sh --build --save
  log "graph saved; starting the server"
fi
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

exec "$@"
