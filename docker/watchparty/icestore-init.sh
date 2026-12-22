#!/bin/sh
# IceStore start script for WatchParty. ZimaOS passes a setting someone left
# empty as an empty string, and upstream's config uses it over its own
# default (a blank PORT would make it listen on a random port). Drop blanks,
# then run upstream's command.
set -eu
for v in $(env | sed -n 's/^\([A-Z][A-Z0-9_]*\)=$/\1/p'); do unset "$v"; done
echo "[icestore] WatchParty on http://<your ZimaOS IP>:7335 (no sign-in needed: create a room and share its link)"
exec "$@"
