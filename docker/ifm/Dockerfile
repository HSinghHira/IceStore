# syntax=docker/dockerfile:1.7
#
# IFM (Improved File Manager) for IceStore. Upstream publishes no image, so
# this builds upstream's own Dockerfile steps from the release tarball:
# composer + compiler.php make the single ifm.php, which runs on PHP's
# built-in server, as upstream's image does. One IceStore start script turns
# sign-in on with a per-install admin password (upstream's compose file ships
# admin/admin) and shows it in a CREDENTIALS box.
#
# To update IFM, change IFM_VERSION below and x-casaos.version in the compose
# file, and raise docker/ifm/VERSION.

ARG IFM_VERSION=v4.2.1

FROM composer:2.11.4 AS img-composer

FROM img-composer AS build
ARG IFM_VERSION
RUN apk add --no-cache bzip2-dev libzip-dev openldap-dev \
 && docker-php-ext-install bz2 ldap zip
ADD https://github.com/misterunknown/ifm/archive/refs/tags/${IFM_VERSION}.tar.gz /tmp/ifm.tar.gz
WORKDIR /usr/src/ifm
RUN tar -xzf /tmp/ifm.tar.gz --strip-components=1 \
 && composer install --optimize-autoloader --no-interaction --ignore-platform-reqs \
 && IFM_VERSION=${IFM_VERSION} php compiler.php --languages=all \
 && test -s dist/ifm.php

FROM php:8.6.1-cli-alpine

RUN apk add --no-cache bzip2-dev libzip-dev openldap-dev libcap-utils su-exec openssl curl \
 && docker-php-ext-install bz2 ldap posix zip \
 && /usr/sbin/setcap CAP_NET_BIND_SERVICE=+eip /usr/local/bin/php \
 && mkdir -p /usr/local/share/webapps/ifm /var/www \
 && rm -rf /var/www/html

COPY --from=build /usr/src/ifm/dist/ifm.php /usr/local/share/webapps/ifm/index.php
COPY --from=build /usr/src/ifm/docker/php.ini /usr/local/share/webapps/ifm/php.ini
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

ENV IFM_ROOT_DIR="/var/www" \
    IFM_ROOT_PUBLIC_URL="" \
    IFM_TMP_DIR="/tmp"

LABEL org.opencontainers.image.title="ifm" \
      org.opencontainers.image.description="IFM file manager with a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /usr/local/share/webapps/ifm
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=10s --start-period=20s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
