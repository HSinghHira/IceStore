# syntax=docker/dockerfile:1.7
#
# CKAN, as upstream ships it, plus:
#   - PostgreSQL 15 (Debian's package) and supervisord, so the database
#     upstream runs as a second container lives in the same one;
#   - one IceStore start script that runs PostgreSQL (the catalog and the DataStore) and Redis inside, keeps CKAN's settings file with its secrets in /data, and makes the first administrator with a password for this install.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ckan/ckan-base:2.12.2

USER 0:0
RUN mkdir -p /etc/postgresql-common/createcluster.d \
 && echo "create_main_cluster = false" > /etc/postgresql-common/createcluster.d/icestore.conf \
 && apt-get update \
 && apt-get install -y --no-install-recommends postgresql-15 supervisor util-linux openssl tzdata curl bash ca-certificates redis-server \
 && rm -rf /var/lib/apt/lists/*
RUN mv /srv/app/ckan.ini /srv/app/ckan.ini.orig \
 && ln -s /data/ckan.ini /srv/app/ckan.ini

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/ckan-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/ckan-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="ckan" \
      org.opencontainers.image.description="CKAN with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 5000
STOPSIGNAL SIGTERM

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
