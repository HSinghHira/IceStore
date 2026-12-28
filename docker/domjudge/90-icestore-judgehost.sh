#!/bin/bash
# IceStore: give the judgehost container its password (the 4th field of
# restapi.secret) in the shared folder it reads JUDGEDAEMON_PASSWORD_FILE from.
set -eu
pw=$(grep -v '^#' /opt/domjudge/domserver/etc/restapi.secret | head -n 1 | cut -f4)
if [ -n "$pw" ]; then
  umask 077
  printf '%s' "$pw" > /data/judgehost/password
  chmod 644 /data/judgehost/password
fi
