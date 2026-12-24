#!/bin/sh
# IceStore start script for Redlib.
#
# Redlib keeps no data and needs no secret; all its settings are REDLIB_*
# variables it reads itself. ZimaOS passes a variable someone left empty as
# an empty string, which Redlib would take as a real value (an empty theme,
# an empty subscription list), so blank REDLIB_* variables are dropped here
# and Redlib uses its own default for them.
set -eu

for name in $(env | sed -n 's/^\(REDLIB_[A-Z0-9_]*\)=$/\1/p'); do
  unset "$name"
done

echo "[icestore] starting redlib on port 8080"
exec /usr/local/bin/redlib --address 0.0.0.0 --port 8080 "$@"
