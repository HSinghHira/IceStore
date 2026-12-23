# syntax=docker/dockerfile:1.7
#
# Kuvasz, as upstream ships it, plus:
#   - PostgreSQL 17 and supervisord, so the database upstream runs as a
#     second container lives in the same one;
#   - one IceStore start script that makes this install's database password
#     and admin password on the first start, keeps them in /data, and writes
#     an empty /config/kuvasz.yml when there is none.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM kuvaszmonitoring/kuvasz:4.11.1

RUN apk add --no-cache bash postgresql17 postgresql17-client postgresql17-contrib supervisor setpriv openssl

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/kuvasz-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/kuvasz-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="kuvasz" \
      org.opencontainers.image.description="Kuvasz uptime monitoring with PostgreSQL inside and per-install passwords" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

HEALTHCHECK --interval=60s --timeout=10s --start-period=120s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/api/v2/health || exit 1

ENTRYPOINT ["/__cacert_entrypoint.sh", "/usr/local/bin/icestore-init"]
CMD []
