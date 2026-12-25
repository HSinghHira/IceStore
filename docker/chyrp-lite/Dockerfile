# syntax=docker/dockerfile:1.7
#
# Chyrp Lite for IceStore. Upstream publishes no image, so this is upstream's
# own Dockerfile (php apache, pdo_pgsql and pdo_mysql, 100M uploads,
# CHYRP_STORAGE_DIR=/data) on the release tarball. Upstream's image runs as
# www-data, which can't write the folders ZimaOS makes (owned by root), so
# icestore-init.sh starts as root, gives /data and the uploads folder to
# www-data and then runs upstream's entrypoint.sh as www-data.
#
# To update Chyrp Lite, change CHYRP_VERSION below and x-casaos.version in the
# compose file, and raise docker/chyrp-lite/VERSION.

ARG CHYRP_VERSION=v2026.03.01

# Upstream builds on PHP 8.3 (its Dockerfile's default), so keep that line.
# auto-update: keep-minor
FROM php:8.3.38-apache-trixie
ARG CHYRP_VERSION

ENV CHYRP_STORAGE_DIR="/data"

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends inotify-tools libonig-dev libpq-dev curl util-linux; \
    rm -rf /var/lib/apt/lists/*; \
    docker-php-ext-install pdo_pgsql pdo_mysql; \
    mkdir -p /data; \
    mv "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini"; \
    sed -i 's/upload_max_filesize = .*/upload_max_filesize = 100M/' "$PHP_INI_DIR/php.ini"; \
    sed -i 's/post_max_size = .*/post_max_size = 100M/' "$PHP_INI_DIR/php.ini"; \
    echo "PassEnv CHYRP_STORAGE_DIR" > /etc/apache2/conf-enabled/chyrp-env.conf

ADD https://github.com/xenocrat/chyrp-lite/archive/refs/tags/${CHYRP_VERSION}.tar.gz /tmp/chyrp.tar.gz
RUN set -eux; \
    rm -rf /var/www/html; mkdir -p /var/www/html; \
    tar -xzf /tmp/chyrp.tar.gz -C /var/www/html --strip-components=1; \
    rm /tmp/chyrp.tar.gz; \
    mv /var/www/html/entrypoint.sh /entrypoint.sh; chmod 755 /entrypoint.sh; \
    rm -f /var/www/html/Dockerfile /var/www/html/docker-compose.yaml; \
    chown -R www-data:www-data /var/www/html /data

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="chyrp-lite" \
      org.opencontainers.image.description="Chyrp Lite blog built from the release" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /var/www/html
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1/favicon.svg || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
