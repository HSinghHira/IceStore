# syntax=docker/dockerfile:1.7
#
# REDAXO in one container: upstream's image on Docker Hub stopped at 5.15,
# so this is the official release zip on PHP with Apache, plus MariaDB and
# supervisord. The whole site (REDAXO, its add-ons, media and settings)
# lives in /data/html, because REDAXO installs and updates add-ons and
# itself in place; the start script copies the release in on first start
# and makes the database and its password. REDAXO's own setup wizard then
# comes with that database filled in and makes the admin.
#
# The PHP tag below is moved by the daily bumper; REDAXO_VERSION is the
# GitHub release, bumped by hand together with docker/redaxo/VERSION.

# auto-update: keep-major
FROM php:8.5.14-apache-trixie

ARG REDAXO_VERSION=5.21.7

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      libzip-dev libpng-dev libjpeg62-turbo-dev libwebp-dev libfreetype-dev libicu-dev \
      mariadb-server supervisor openssl tzdata unzip \
 && docker-php-ext-configure gd --with-jpeg --with-webp --with-freetype \
 && docker-php-ext-install -j"$(nproc)" pdo_mysql gd intl zip exif \
 && rm -rf /var/lib/apt/lists/* \
 && a2enmod rewrite headers \
 && printf 'upload_max_filesize=64M\npost_max_size=64M\nmemory_limit=256M\n' > /usr/local/etc/php/conf.d/redaxo.ini \
 && printf '<Directory /var/www/html/>\n    Options FollowSymLinks\n    AllowOverride All\n    Require all granted\n</Directory>\n' > /etc/apache2/conf-enabled/redaxo.conf \
 && sed -i 's/^Listen 80$/Listen 8080/' /etc/apache2/ports.conf \
 && sed -i 's/<VirtualHost \*:80>/<VirtualHost *:8080>/' /etc/apache2/sites-available/000-default.conf

ADD https://github.com/redaxo/core/releases/download/${REDAXO_VERSION}/redaxo_${REDAXO_VERSION}.zip /tmp/redaxo.zip
RUN mkdir -p /opt/redaxo \
 && unzip -q /tmp/redaxo.zip -d /opt/redaxo \
 && rm -f /tmp/redaxo.zip \
 && test -f /opt/redaxo/index.php \
 && sed -i '/^db:/,/^[a-z]/{s/^        host: localhost$/        host: 127.0.0.1/;s/^        login: root$/        login: redaxo/;s/^        name: redaxo5$/        name: redaxo/}' /opt/redaxo/redaxo/src/core/default.config.yml \
 && grep -q '^        login: redaxo$' /opt/redaxo/redaxo/src/core/default.config.yml \
 && chown -R www-data:www-data /opt/redaxo

WORKDIR /

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/redaxo-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/redaxo-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="redaxo" \
      org.opencontainers.image.description="REDAXO CMS release with MariaDB in one container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=90s --retries=5 \
  CMD curl -fs -o /dev/null http://127.0.0.1:8080/redaxo/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["supervisord", "-n", "-c", "/etc/supervisor/icestore.conf"]
