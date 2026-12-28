# syntax=docker/dockerfile:1.7
#
# AYON, as upstream ships it, plus:
#   - PostgreSQL 17 (Debian's package) and supervisord, so the database
#     upstream runs as a second container lives in the same one;
#   - one IceStore start script that runs PostgreSQL and Redis inside, with a database password and a password pepper made on the first start and kept in /data.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ynput/ayon:1.18.3-20261222

USER 0:0
RUN mkdir -p /etc/postgresql-common/createcluster.d \
 && echo "create_main_cluster = false" > /etc/postgresql-common/createcluster.d/icestore.conf \
 && apt-get update \
 && apt-get install -y --no-install-recommends postgresql-17 supervisor util-linux openssl tzdata curl bash ca-certificates redis-server \
 && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/ayon-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/ayon-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="ayon" \
      org.opencontainers.image.description="AYON with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 5000
STOPSIGNAL SIGTERM

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
