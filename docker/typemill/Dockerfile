# syntax=docker/dockerfile:1.7
#
# Typemill for IceStore. Upstream publishes no image, so this follows
# upstream's own Dockerfile (php apache, mod_rewrite, gd with jpeg, composer
# for system/vendor, the default content kept aside) on the release tarball.
# icestore-init.sh fills empty data folders from those defaults, as upstream's
# init-server does, and starts Apache.
#
# To update Typemill, change TYPEMILL_VERSION below and x-casaos.version in
# the compose file, and raise docker/typemill/VERSION.

ARG TYPEMILL_VERSION=v2.29.2

FROM composer:2.11.4 AS img-composer

FROM img-composer AS build
ARG TYPEMILL_VERSION
ADD https://github.com/typemill/typemill/archive/refs/tags/${TYPEMILL_VERSION}.tar.gz /tmp/typemill.tar.gz
WORKDIR /src
RUN tar -xzf /tmp/typemill.tar.gz --strip-components=1 \
 && composer install --no-dev --no-interaction --ignore-platform-reqs \
 && if [ -f system/typemill/author/js/vue.global.prod.js ]; then \
      mv system/typemill/author/js/vue.global.prod.js system/typemill/author/js/vue.js; fi \
 && mkdir /out \
 && cp -a system index.php .htaccess cache content data media settings themes plugins /out/ \
 && test -f /out/system/vendor/autoload.php

# Typemill supports PHP up to 8.5 (composer.json), so keep the 8.5 line.
# auto-update: keep-minor
FROM php:8.5.14-apache-trixie

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends zlib1g-dev libpng-dev libjpeg-dev curl; \
    docker-php-ext-configure gd --with-jpeg; \
    docker-php-ext-install gd; \
    rm -rf /var/lib/apt/lists/*; \
    a2enmod rewrite; \
    echo "ServerName 127.0.0.1" >> /etc/apache2/apache2.conf; \
    sed -i 's/AllowOverride None/AllowOverride All/' /etc/apache2/apache2.conf

COPY --from=build /out/ /var/www/html/
RUN set -eux; cd /var/www/html; \
    for d in content themes media settings plugins data; do \
      mkdir -p "/opt/typemill-defaults/$d"; cp -a "$d/." "/opt/typemill-defaults/$d/"; \
    done; \
    chown -R www-data:www-data /var/www/html

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

# Upstream's image sets this for running behind a reverse proxy.
ENV TYPEMILL_PROXY_DETECTION=true

LABEL org.opencontainers.image.title="typemill" \
      org.opencontainers.image.description="Typemill flat-file CMS built from the release" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /var/www/html
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["apache2-foreground"]
