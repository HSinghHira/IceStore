#!/bin/sh
# Copies the config.php that FOSSBilling's installer (or its settings) writes
# into /data, so it survives a container update. Checks every 10 seconds.
while :; do
  if [ -s /var/www/html/config.php ] && ! cmp -s /var/www/html/config.php /data/config.php; then
    cp -f /var/www/html/config.php /data/config.php.tmp && mv -f /data/config.php.tmp /data/config.php
    echo "[icestore] saved config.php to /data"
  fi
  sleep 10
done
