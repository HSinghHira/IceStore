#!/bin/sh
# IceStore start script for Lottie Open Studio. The editor is a static web
# app that keeps everything in your browser, so there is nothing to set up:
# this only hands over to nginx (through the image's own entrypoint, which
# tunes worker processes).
set -eu
exec /docker-entrypoint.sh "$@"
