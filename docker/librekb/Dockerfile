# syntax=docker/dockerfile:1.7
#
# LibreKB in one container: upstream publishes no image, so this is
# upstream's own Dockerfile recipe (PHP with Apache, rewrite on, the
# pdo_mysql and zip extensions) on the release tarball, plus MariaDB and
# supervisord (whose Python also runs config.patch.py). config.php reads its settings from the environment; the
# start script fills them in and makes the database password on first
# start. Uploads and the database live in /data.
#
# The PHP tag below is moved by the daily bumper; LIBREKB_VERSION is the
# GitHub release, bumped by hand together with docker/librekb/VERSION.

FROM php:8.5.14-apache-trixie

ARG LIBREKB_VERSION=v2.3.6

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      libzip-dev mariadb-server supervisor openssl tzdata \
 && docker-php-ext-install pdo_mysql mysqli zip \
 && rm -rf /var/lib/apt/lists/* \
 && a2enmod rewrite \
 && printf 'upload_max_filesize=12M\npost_max_size=128M\n' > /usr/local/etc/php/conf.d/uploads.ini \
 && printf '<Directory /var/www/html/>\n    Options FollowSymLinks\n    AllowOverride All\n    Require all granted\n</Directory>\n' > /etc/apache2/conf-enabled/librekb.conf \
 && sed -i 's/^Listen 80$/Listen 8080/' /etc/apache2/ports.conf \
 && sed -i 's/<VirtualHost \*:80>/<VirtualHost *:8080>/' /etc/apache2/sites-available/000-default.conf

ADD https://github.com/michaelstaake/LibreKB/archive/refs/tags/${LIBREKB_VERSION}.tar.gz /tmp/librekb.tar.gz
COPY config.patch.py /tmp/config.patch.py
RUN tar -xzf /tmp/librekb.tar.gz -C /var/www/html --strip-components=1 \
 && rm -f /tmp/librekb.tar.gz /var/www/html/docker-compose.yml /var/www/html/Dockerfile \
 && python3 /tmp/config.patch.py /var/www/html/config.example.php /var/www/html/config.php \
 && rm -f /tmp/config.patch.py \
 && cp -a /var/www/html/storage /opt/librekb-storage \
 && chown -R www-data:www-data /var/www/html

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/librekb-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/librekb-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="librekb" \
      org.opencontainers.image.description="LibreKB knowledge base with MariaDB in one container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=90s --retries=5 \
  CMD curl -fs -o /dev/null http://127.0.0.1:8080/login || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["supervisord", "-n", "-c", "/etc/supervisor/icestore.conf"]
