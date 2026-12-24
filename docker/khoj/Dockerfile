# syntax=docker/dockerfile:1.7
#
# Khoj, as upstream ships it, plus PostgreSQL inside and one IceStore
# start script: per-install secrets and database password, made on the first
# start and kept in /data. supervisord runs PostgreSQL and Khoj.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/khoj-ai/khoj:2.0.0

USER root
RUN apt-get update && apt-get install -y --no-install-recommends postgresql postgresql-contrib supervisor openssl util-linux curl ca-certificates tzdata && rm -rf /var/lib/apt/lists/* \
 && apt-get update && apt-get install -y --no-install-recommends "postgresql-$(ls /usr/lib/postgresql)-pgvector" && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/khoj-svc
COPY supervisord.conf /etc/icestore-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/khoj-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="khoj" \
      org.opencontainers.image.description="Khoj with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
