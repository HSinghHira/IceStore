# syntax=docker/dockerfile:1.7
#
# Infisical, as upstream ships it, plus PostgreSQL inside and one IceStore
# start script: per-install secrets and database password, made on the first
# start and kept in /data. supervisord runs PostgreSQL and Infisical.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM infisical/infisical:v0.167.31

USER root
RUN apt-get update && apt-get install -y --no-install-recommends postgresql postgresql-contrib supervisor openssl util-linux curl ca-certificates tzdata redis-server && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/infisical-svc
COPY supervisord.conf /etc/icestore-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/infisical-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="infisical" \
      org.opencontainers.image.description="Infisical with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
