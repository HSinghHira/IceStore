# syntax=docker/dockerfile:1.7
#
# ZoneMinder's official image (Debian trixie, s6-overlay), as upstream ships
# it, plus:
#   - MariaDB (Debian's package) as one more s6 service, on a socket only,
#     so the database upstream expects in a second container lives in the
#     same one; upstream's init-db waits for it and loads the schema;
#   - one IceStore start script that makes the database and a per-install
#     database password on the first start (kept in /config) and moves
#     go2rtc's WebRTC port to 7674, the number published outside.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM zoneminderhq/zoneminder:1.39.62

RUN apt-get update \
 && apt-get install -y --no-install-recommends mariadb-server openssl \
 && rm -rf /var/lib/apt/lists/* /var/lib/mysql/*

# svc-mariadb starts with the other services; upstream's init-db depends on it.
COPY s6/ /etc/s6-overlay/s6-rc.d/
RUN chmod +x /etc/s6-overlay/s6-rc.d/svc-mariadb/run \
 && touch /etc/s6-overlay/user-bundles.d/user/contents.d/svc-mariadb \
          /etc/s6-overlay/s6-rc.d/init-db/dependencies.d/svc-mariadb

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="zoneminder" \
      org.opencontainers.image.description="ZoneMinder with MariaDB inside and a per-install database password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

# The database lives on the socket; these reach every s6 service.
ENV ZM_DB_HOST=localhost:/run/mysqld/mysqld.sock \
    ZM_DB_NAME=zm \
    ZM_DB_USER=zmuser \
    ZM_DB_PASS_FILE=/config/icestore/db-password

# The script ends with `exec /init`, so s6-overlay still runs as PID 1.
ENTRYPOINT ["/usr/local/bin/icestore-init"]
