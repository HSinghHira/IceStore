# syntax=docker/dockerfile:1.7
#
# Flagsmith for IceStore, in one container: upstream's unified image (API +
# dashboard, Wolfi base) plus PostgreSQL 18 from Wolfi's packages, so the
# separate postgres container upstream's compose file uses is not needed.
# One start script:
#   - makes the database, its password and DJANGO_SECRET_KEY on the first
#     start (kept in /data);
#   - starts PostgreSQL, then upstream's `flagsmith migrate-and-serve` as
#     "nobody", and stops PostgreSQL cleanly when the container stops.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM flagsmith/flagsmith:2.301.2

USER root
RUN apk add --no-cache postgresql-18 postgresql-18-client su-exec openssl curl \
 && (id postgres >/dev/null 2>&1 || adduser -D -H -h /data/postgres -s /bin/sh postgres) \
 && test -x /usr/bin/initdb && test -x /usr/bin/pg_ctl
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="flagsmith" \
      org.opencontainers.image.description="Flagsmith with PostgreSQL inside" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1:8000/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["migrate-and-serve"]
