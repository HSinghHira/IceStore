# syntax=docker/dockerfile:1.7
#
# Atheos in one container: upstream publishes no image, so this is the
# release tarball on PHP with Apache, as upstream's Apache guide sets it
# up (with git for the built-in Git panel). The whole app lives in
# /data/html, because Atheos keeps its users, settings, plugins, themes
# and your projects (workspace/) inside its own folder and updates itself
# there. Atheos's own install page makes the first user.
#
# The PHP tag below is moved by the daily bumper; ATHEOS_VERSION is the
# GitHub release, bumped by hand together with docker/atheos/VERSION.

# auto-update: keep-minor
FROM php:8.4.29-apache-trixie

ARG ATHEOS_VERSION=v5.5.0

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      libzip-dev git openssh-client tzdata \
 && docker-php-ext-install -j"$(nproc)" zip \
 && rm -rf /var/lib/apt/lists/* \
 && printf 'upload_max_filesize=64M\npost_max_size=64M\nmemory_limit=256M\nexpose_php=Off\ndisplay_errors=Off\nlog_errors=On\n' > /usr/local/etc/php/conf.d/atheos.ini \
 && sed -i 's/^Listen 80$/Listen 8080/' /etc/apache2/ports.conf \
 && sed -i 's/<VirtualHost \*:80>/<VirtualHost *:8080>/' /etc/apache2/sites-available/000-default.conf

ADD https://github.com/Atheos/Atheos/archive/refs/tags/${ATHEOS_VERSION}.tar.gz /tmp/atheos.tar.gz
RUN mkdir -p /opt/atheos \
 && tar -xzf /tmp/atheos.tar.gz -C /opt/atheos --strip-components=1 \
 && rm -f /tmp/atheos.tar.gz \
 && test -f /opt/atheos/components/install/process.php \
 && chown -R www-data:www-data /opt/atheos

WORKDIR /

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="atheos" \
      org.opencontainers.image.description="Atheos web IDE release on PHP with Apache" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=5 \
  CMD curl -fs -o /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["apache2-foreground"]
