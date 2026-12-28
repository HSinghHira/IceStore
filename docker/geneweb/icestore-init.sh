#!/bin/sh
# IceStore start script for GeneWeb. Runs as root, once per start: makes the
# data folder (a root-owned ZimaOS bind folder) belong to the geneweb user,
# then runs upstream's geneweb-launch.sh as that user. On the first start that
# script makes the family tree and a random wizard (editor) password, and
# prints both in the log.
set -eu
chown -R geneweb:geneweb "$GENEWEB_DATA_PATH" /usr/local/share/geneweb/etc
exec setpriv --reuid=geneweb --regid=geneweb --init-groups "$@"
