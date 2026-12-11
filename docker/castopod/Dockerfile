# syntax=docker/dockerfile:1.7
#
# Castopod, as upstream ships it (FrankenPHP + s6-overlay, runs as
# www-data), plus the MariaDB its compose file runs next to it. MariaDB from
# Debian is one more s6 service, and Castopod's own bootstrap (migrations)
# waits for it. One IceStore start script makes the analytics salt and the
# database password once per install, creates the database on the first
# start and hands over to upstream's entrypoint as www-data.

FROM castopod/castopod:1.15.7
USER root

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends mariadb-server mariadb-client util-linux openssl; \
    rm -rf /var/lib/apt/lists/*; \
    mkdir -p /run/mysqld /data; \
    chown www-data:www-data /run/mysqld /data

# MariaDB as an s6 longrun, a oneshot that waits for it, and Castopod's
# bootstrap made to depend on that oneshot.
COPY --chown=www-data:www-data s6/mariadb /etc/s6-overlay/s6-rc.d/mariadb
COPY --chown=www-data:www-data s6/mariadb-ready /etc/s6-overlay/s6-rc.d/mariadb-ready
RUN set -eux; \
    chmod +x /etc/s6-overlay/s6-rc.d/mariadb/run /etc/s6-overlay/s6-rc.d/mariadb-ready/wait.sh; \
    touch /etc/s6-overlay/s6-rc.d/user/contents.d/mariadb \
          /etc/s6-overlay/s6-rc.d/user/contents.d/mariadb-ready \
          /etc/s6-overlay/s6-rc.d/bootstrap/dependencies.d/mariadb-ready; \
    chown -R www-data:www-data /etc/s6-overlay/s6-rc.d

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="castopod" \
      org.opencontainers.image.description="Castopod with MariaDB inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["docker-php-serversideup-entrypoint", "/init"]
