#!/bin/sh
# IceStore start script for Srcbook. Makes sure the data folders exist (a
# fresh ZimaOS bind folder is empty), then starts Srcbook.
set -eu
mkdir -p /root/.srcbook /root/.npm
exec "$@"
