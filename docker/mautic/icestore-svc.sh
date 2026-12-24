#!/bin/bash
# Starts one Mautic service for supervisord (see supervisord.conf). Settings
# come from the environment icestore-init exported.
set -eu
installed() {
  php -r "include('/var/www/html/config/local.php'); exit(!empty(\$parameters['db_driver']) && !empty(\$parameters['site_url']) ? 0 : 1);" 2>/dev/null
}
case $1 in
  mariadb)
    exec mariadbd --no-defaults --user=mysql --datadir=/data/mysql --socket=/run/mysqld/mysqld.sock \
      --bind-address=127.0.0.1 --port=3306 --pid-file=/run/mysqld/mysqld.pid \
      --character-set-server=utf8mb4 --collation-server=utf8mb4_unicode_ci
    ;;
  web)
    export DOCKER_MAUTIC_ROLE=mautic_web
    exec /entrypoint.sh apache2-foreground
    ;;
  cron)
    export DOCKER_MAUTIC_ROLE=mautic_cron
    exec /entrypoint.sh
    ;;
  worker)
    export DOCKER_MAUTIC_ROLE=mautic_worker
    exec /entrypoint.sh
    ;;
  install)
    # First start only: install Mautic with the per-install admin, so nobody
    # else can claim the web installer.
    if installed; then echo "[install] Mautic is already installed"; exit 0; fi
    until curl -fsS -o /dev/null http://127.0.0.1/ 2>/dev/null || curl -sS -o /dev/null -w '%{http_code}' http://127.0.0.1/ 2>/dev/null | grep -q '^[23]'; do sleep 3; done
    echo "[install] installing Mautic, this takes a minute or two"
    cd /var/www/html
    su -s /bin/bash www-data -c "php bin/console mautic:install --force -n \
      --db_driver=pdo_mysql --db_host=127.0.0.1 --db_port=3306 --db_name=mautic --db_user=mautic \
      --db_password=\"\$MAUTIC_DB_PASSWORD\" --db_backup_tables=false \
      --admin_firstname=Admin --admin_lastname=User --admin_username=\"\$ADMIN_USERNAME\" \
      --admin_email=\"\$ADMIN_EMAIL\" --admin_password=\"\$ADMIN_PASSWORD\" \"\$PUBLIC_URL\""
    echo "[install] done"
    ;;
  *) echo "unknown service $1"; exit 1 ;;
esac
