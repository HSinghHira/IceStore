# syntax=docker/dockerfile:1.7
#
# Cloudlog for IceStore, in one container. Upstream publishes no image; its
# docker-compose.yml builds a php apache web image (Dockerfile) and a MariaDB
# image that loads install/assets/install.sql (Dockerfile-db). This is the web
# image's steps on the release tarball, plus MariaDB from Debian's apt and
# supervisord to run both. icestore-init.sh does script.sh's job (fills the
# config templates) and makes the database, its password, the encryption key
# and the first user's password per install.
#
# To update Cloudlog, change CLOUDLOG_VERSION below and x-casaos.version in
# the compose file, and raise docker/cloudlog/VERSION.

ARG CLOUDLOG_VERSION=3.2.0

# Upstream builds on PHP 8.5 (its Dockerfile), so keep that line.
# auto-update: keep-minor
FROM php:8.5.14-apache-trixie
ARG CLOUDLOG_VERSION

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        libcurl4-openssl-dev libxml2-dev libzip-dev zlib1g-dev libpng-dev libonig-dev \
        mariadb-server mariadb-client supervisor openssl curl util-linux; \
    rm -rf /var/lib/apt/lists/*; \
    docker-php-ext-install pdo_mysql mysqli gd mbstring zip xml; \
    a2enmod rewrite; \
    printf '%s\n' "upload_max_filesize = 30M" "post_max_size = 35M" "memory_limit = 64M" \
        "max_execution_time = 300" "max_input_time = 300" > /usr/local/etc/php/conf.d/uploads.ini

ADD https://github.com/magicbug/Cloudlog/archive/refs/tags/${CLOUDLOG_VERSION}.tar.gz /tmp/cloudlog.tar.gz
RUN set -eux; \
    rm -rf /var/www/html; mkdir -p /var/www/html; \
    tar -xzf /tmp/cloudlog.tar.gz -C /var/www/html --strip-components=1; \
    rm /tmp/cloudlog.tar.gz; \
    cd /var/www/html; \
    mkdir -p /opt/cloudlog; \
    mv install /opt/cloudlog/install; \
    rm -rf cypress cypress.config.js tests Dockerfile Dockerfile-db docker-compose.yml script.sh; \
    for d in uploads backup updates assets/qslcard assets/json images/eqsl_card_images; do \
      mkdir -p "$d" "/opt/cloudlog/defaults/$d"; cp -a "$d/." "/opt/cloudlog/defaults/$d/"; \
    done

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY supervisord.conf /etc/supervisor/cloudlog.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="cloudlog" \
      org.opencontainers.image.description="Cloudlog amateur radio logbook with MariaDB in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /var/www/html
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=10s --start-period=90s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1/index.php/user/login || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
