# syntax=docker/dockerfile:1.7
#
# Cypht, as upstream ships it, set up to need nothing else: SQLite in the
# data folder instead of the MariaDB container upstream's example uses, and
# one IceStore start script that makes the first account's password on first
# start (kept in /var/lib/hm3) and prints it in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM cypht/cypht:2.15.0

# Upstream's image turns the Xdebug debugger on; a mail server for daily
# use doesn't need it.
RUN apt-get update \
 && apt-get install -y --no-install-recommends openssl \
 && rm -rf /var/lib/apt/lists/* \
 && rm -f /usr/local/etc/php/conf.d/xdebug.ini /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="cypht" \
      org.opencontainers.image.description="Cypht with SQLite inside and a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
