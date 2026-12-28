# syntax=docker/dockerfile:1.7
#
# Aimeos (the aimeos/aimeos Laravel shop) made with composer at build time,
# on PHP with Apache, plus MariaDB (Debian's package) and supervisord, and
# one IceStore start script that writes the settings file with this
# install's APP_KEY and database password, sets up the shop on the first
# start and makes the first administrator with a password for this install.
#
# The daily bumper (update-upstream.yml) moves the PHP tag below.

# auto-update: keep-minor
FROM php:8.4.29-apache-trixie

ARG AIMEOS_VERSION=2026.10.4
COPY --from=mlocati/php-extension-installer:2.13.4 /usr/bin/install-php-extensions /usr/local/bin/
COPY --from=composer:2.11.4 /usr/bin/composer /usr/local/bin/composer
RUN apt-get update \
 && apt-get install -y --no-install-recommends mariadb-server supervisor openssl unzip git ca-certificates curl \
 && rm -rf /var/lib/apt/lists/* \
 && install-php-extensions gd intl pdo_mysql zip bcmath exif \
 && a2enmod rewrite \
 && sed -ri 's#DocumentRoot /var/www/html#DocumentRoot /var/www/html/public#' /etc/apache2/sites-available/000-default.conf \
 && printf '<Directory /var/www/html/public>\n  AllowOverride All\n</Directory>\n' > /etc/apache2/conf-enabled/aimeos.conf \
 && cd / && rm -rf /var/www/html \
 && COMPOSER_ALLOW_SUPERUSER=1 composer create-project --no-interaction --no-scripts --no-dev \
      "aimeos/aimeos:${AIMEOS_VERSION}" /var/www/html \
 && cd /var/www/html \
 && cp .env.example .env \
 && COMPOSER_ALLOW_SUPERUSER=1 composer run-script post-autoload-dump --no-interaction \
 && php artisan vendor:publish --tag=laravel-assets --ansi \
 && php artisan vendor:publish --tag=public --ansi \
 && rm .env \
 && ln -s /data/.env .env \
 && mv storage storage.dist \
 && ln -s /data/storage storage \
 && mkdir -p /data && rm -rf public/aimeos \
 && ln -s /data/media public/aimeos \
 && rm -rf /root/.composer /root/.cache /tmp/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY supervisord.conf /etc/aimeos-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="aimeos" \
      org.opencontainers.image.description="Aimeos shop with MariaDB and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["supervisord", "-n", "-c", "/etc/aimeos-supervisord.conf"]
