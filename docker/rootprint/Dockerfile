# syntax=docker/dockerfile:1.7
#
# Rootprint, as upstream ships it, plus:
#   - PostgreSQL 17 (Debian's package) and supervisord, so the database
#     upstream runs as a second container lives in the same one;
#   - one IceStore start script that runs the database inside, with a database password made on the first start and kept in /data, and points Rootprint at the Quickwit container.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/rootprint/rootprint:0.4.7

USER 0:0
RUN mkdir -p /etc/postgresql-common/createcluster.d \
 && echo "create_main_cluster = false" > /etc/postgresql-common/createcluster.d/icestore.conf \
 && apt-get update \
 && apt-get install -y --no-install-recommends postgresql-17 supervisor util-linux openssl tzdata curl bash ca-certificates \
 && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/rootprint-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/rootprint-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="rootprint" \
      org.opencontainers.image.description="Rootprint with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8282
STOPSIGNAL SIGTERM

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
