# syntax=docker/dockerfile:1.7
#
# OpenCart in one container: upstream publishes no image, so this is the
# official release zip on PHP with Apache (the extensions upstream's own
# Dockerfile adds), plus MariaDB and supervisord. The whole shop lives in
# /data/html, because OpenCart installs extensions and themes in place.
# The start script installs the shop on first start with upstream's
# cli_install.php (admin password made for this install) and writes
# PUBLIC_URL into both config files on every start.
#
# The PHP tag below is moved by the daily bumper; OPENCART_VERSION is the
# GitHub release, bumped by hand together with docker/opencart/VERSION.

# auto-update: keep-minor
FROM php:8.4.29-apache-trixie

ARG OPENCART_VERSION=4.1.0.4

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      libzip-dev libpng-dev libjpeg62-turbo-dev libwebp-dev libfreetype-dev \
      mariadb-server supervisor openssl tzdata unzip \
 && docker-php-ext-configure gd --with-jpeg --with-webp --with-freetype \
 && docker-php-ext-install -j"$(nproc)" mysqli gd zip \
 && rm -rf /var/lib/apt/lists/* \
 && a2enmod rewrite headers \
 && printf 'upload_max_filesize=64M\npost_max_size=64M\nmemory_limit=256M\n' > /usr/local/etc/php/conf.d/opencart.ini \
 && printf '<Directory /var/www/html/>\n    Options FollowSymLinks\n    AllowOverride All\n    Require all granted\n</Directory>\n' > /etc/apache2/conf-enabled/opencart.conf \
 && sed -i 's/^Listen 80$/Listen 8080/' /etc/apache2/ports.conf \
 && sed -i 's/<VirtualHost \*:80>/<VirtualHost *:8080>/' /etc/apache2/sites-available/000-default.conf

ADD https://github.com/opencart/opencart/releases/download/${OPENCART_VERSION}/opencart-${OPENCART_VERSION}.zip /tmp/opencart.zip
RUN unzip -q /tmp/opencart.zip -d /tmp/oc \
 && mv /tmp/oc/upload /opt/opencart \
 && rm -rf /tmp/oc /tmp/opencart.zip \
 && test -f /opt/opencart/install/cli_install.php \
 && chown -R www-data:www-data /opt/opencart

WORKDIR /

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/opencart-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/opencart-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="opencart" \
      org.opencontainers.image.description="OpenCart release with MariaDB in one container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fs -o /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["supervisord", "-n", "-c", "/etc/supervisor/icestore.conf"]
