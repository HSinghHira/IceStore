# syntax=docker/dockerfile:1.7
#
# Sylius (the sylius/sylius-standard shop) made with composer and built with
# Node at build time, on PHP with Apache, plus MariaDB (Debian's package) and
# supervisord, and one IceStore start script that writes the settings with
# this install's APP_SECRET, JWT keys and database password, installs the
# shop on the first start and makes the first administrator with a password
# for this install.
#
# ux:icons:lock saves the icons the pages use into the image, so the admin
# panel does not fetch them from api.iconify.design while it runs.
#
# webpack is held at 5.111: @symfony/stimulus-bridge 3 needs a file that
# webpack 5.112 removed.
#
# The daily bumper (update-upstream.yml) moves the PHP tag below.

# auto-update: keep-minor
FROM php:8.4.29-apache-trixie

ARG SYLIUS_VERSION=2.3.1
COPY --from=mlocati/php-extension-installer:2.13.4 /usr/bin/install-php-extensions /usr/local/bin/
COPY --from=composer:2.11.4 /usr/bin/composer /usr/local/bin/composer
COPY --from=node:24.24.0-trixie-slim /usr/local /opt/node
ENV APP_ENV=prod APP_DEBUG=0
RUN apt-get update \
 && apt-get install -y --no-install-recommends mariadb-server supervisor openssl unzip git ca-certificates curl \
 && rm -rf /var/lib/apt/lists/* \
 && install-php-extensions intl gd exif pdo_mysql zip opcache \
 && printf 'memory_limit=512M\nupload_max_filesize=32M\npost_max_size=32M\n' > /usr/local/etc/php/conf.d/sylius.ini \
 && a2enmod rewrite \
 && sed -ri 's#DocumentRoot /var/www/html#DocumentRoot /var/www/sylius/public#' /etc/apache2/sites-available/000-default.conf \
 && printf '<Directory /var/www/sylius/public>\n  AllowOverride All\n  Require all granted\n  FallbackResource /index.php\n</Directory>\n' > /etc/apache2/conf-enabled/sylius.conf \
 && COMPOSER_ALLOW_SUPERUSER=1 composer create-project --no-interaction --no-install --no-scripts \
      "sylius/sylius-standard:${SYLIUS_VERSION}" /var/www/sylius \
 && cd /var/www/sylius \
 && COMPOSER_ALLOW_SUPERUSER=1 composer install --no-interaction --no-dev --no-scripts --optimize-autoloader \
 && PATH=/opt/node/bin:$PATH npm pkg set overrides.webpack=5.111.1 \
 && PATH=/opt/node/bin:$PATH npm install --no-audit --no-fund \
 && PATH=/opt/node/bin:$PATH npm run build:prod \
 && rm -rf node_modules /opt/node /root/.npm /root/.composer /root/.cache \
 && php bin/console assets:install public --no-interaction \
 && php bin/console ux:icons:lock --no-interaction \
 && rm -rf var/cache/* var/log/* \
 && mv public/media public/media.dist \
 && ln -s /data/media public/media \
 && ln -s /data/.env.local .env.local \
 && rm -rf config/jwt config/encryption \
 && ln -s /data/jwt config/jwt \
 && ln -s /data/encryption config/encryption \
 && chown -R www-data:www-data var

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY supervisord.conf /etc/sylius-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="sylius" \
      org.opencontainers.image.description="Sylius shop with MariaDB and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /var/www/sylius
EXPOSE 80
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["supervisord", "-n", "-c", "/etc/sylius-supervisord.conf"]
