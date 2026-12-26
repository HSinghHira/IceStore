#!/bin/sh
# Bar Assistant's setup (99-bass) runs as root here and leaves the SQLite
# database and upload folders owned by root; php-fpm runs as www-data and
# must write them. Runs once after 99-bass, before php-fpm.
chown -R www-data:www-data /var/www/cocktails/storage
