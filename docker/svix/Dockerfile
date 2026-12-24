# syntax=docker/dockerfile:1.7
#
# Svix (the open-source webhooks server) for IceStore, in one container:
# upstream's svix-server image (Wolfi base) plus PostgreSQL 18 from Wolfi's
# packages. The queue and cache run in memory (upstream's single-server
# option), so no Redis is needed. One start script:
#   - makes the database, SVIX_JWT_SECRET, SVIX_MAIN_SECRET and an API token
#     on the first start (kept in /data);
#   - starts PostgreSQL, then upstream's launch-svix-server (migrations,
#     then the server) as its own user, and stops PostgreSQL cleanly after.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM svix/svix-server:v1.107.1

USER root
RUN apk add --no-cache postgresql-18 postgresql-18-client su-exec curl \
 && (id postgres >/dev/null 2>&1 || adduser -D -H -h /data/postgres -s /bin/sh postgres) \
 && test -x /usr/bin/initdb && test -x /usr/bin/pg_ctl
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="svix" \
      org.opencontainers.image.description="Svix webhooks server with PostgreSQL inside" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1:8071/api/v1/health || exit 1

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/icestore-init"]
CMD ["/usr/local/bin/launch-svix-server"]
