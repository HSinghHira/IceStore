# syntax=docker/dockerfile:1.7
#
# Misskey, as upstream ships it, plus:
#   - PostgreSQL, Redis and supervisord, so the database and the cache upstream
#     runs as other containers live in the same one;
#   - one IceStore start script that makes the database password for this
#     install (kept in /icestore) and writes Misskey's config file.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM misskey/misskey:2026.12.0

USER root
RUN apt-get update && apt-get install -y --no-install-recommends util-linux openssl curl ca-certificates tzdata supervisor postgresql postgresql-contrib redis-server && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/misskey-svc
COPY supervisord.conf /etc/icestore-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/misskey-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="misskey" \
      org.opencontainers.image.description="Misskey with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
