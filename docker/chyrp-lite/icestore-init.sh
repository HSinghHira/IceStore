#!/bin/sh
# Chyrp Lite start script for IceStore. ZimaOS makes /data and the uploads
# folder owned by root; Chyrp Lite runs as www-data, as upstream's image does.
# Give both folders to www-data, then run upstream's entrypoint.sh (it finishes
# an upgrade after a new version and starts Apache) as www-data.
set -eu
mkdir -p /data /var/www/html/uploads
chown -R www-data:www-data /data /var/www/html/uploads
# Apache reopens /dev/stderr; let www-data write to the log Docker gave root.
chown www-data "/proc/$$/fd/1" "/proc/$$/fd/2"
exec setpriv --reuid=www-data --regid=www-data --init-groups /entrypoint.sh
