# syntax=docker/dockerfile:1.7
#
# LiteCart in one container: upstream publishes no image, so this is
# upstream's own Dockerfile recipe (PHP with Apache and the gd, mysqli,
# zip, intl and curl extensions) on the release tarball, plus MariaDB and
# supervisord. The whole shop lives in /data/html, because LiteCart's
# add-ons (vMods) and updates change it in place. The start script
# installs the shop on first start with upstream's CLI installer and an
# admin password made for this install.
#
# The PHP tag below is moved by the daily bumper; LITECART_VERSION is the
# GitHub release, bumped by hand together with docker/litecart/VERSION.

# auto-update: keep-minor
FROM php:8.4.29-apache-trixie

ARG LITECART_VERSION=2.7.3

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      libzip-dev libpng-dev libjpeg62-turbo-dev libfreetype-dev libicu-dev libcurl4-openssl-dev \
      mariadb-server supervisor openssl tzdata \
 && docker-php-ext-configure gd --with-jpeg --with-freetype \
 && docker-php-ext-install -j"$(nproc)" gd mysqli zip intl curl \
 && rm -rf /var/lib/apt/lists/* \
 && a2enmod rewrite headers expires \
 && printf 'upload_max_filesize=50M\npost_max_size=50M\nmemory_limit=256M\nmax_execution_time=300\nexpose_php=Off\n' > /usr/local/etc/php/conf.d/litecart.ini \
 && printf '<Directory /var/www/html/>\n    Options FollowSymLinks\n    AllowOverride All\n    Require all granted\n</Directory>\n' > /etc/apache2/conf-enabled/litecart.conf \
 && sed -i 's/^Listen 80$/Listen 8080/' /etc/apache2/ports.conf \
 && sed -i 's/<VirtualHost \*:80>/<VirtualHost *:8080>/' /etc/apache2/sites-available/000-default.conf

ADD https://github.com/litecart/litecart/archive/refs/tags/${LITECART_VERSION}.tar.gz /tmp/litecart.tar.gz
RUN mkdir -p /tmp/lc \
 && tar -xzf /tmp/litecart.tar.gz -C /tmp/lc --strip-components=1 \
 && mv /tmp/lc/public_html /opt/litecart \
 && rm -rf /tmp/lc /tmp/litecart.tar.gz \
 && test -f /opt/litecart/install/install.php \
 && chown -R www-data:www-data /opt/litecart

WORKDIR /

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/litecart-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/litecart-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="litecart" \
      org.opencontainers.image.description="LiteCart release with MariaDB in one container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fs -o /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["supervisord", "-n", "-c", "/etc/supervisor/icestore.conf"]
