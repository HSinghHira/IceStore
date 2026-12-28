# syntax=docker/dockerfile:1.7
#
# SOLECTRUS, as upstream ships it, plus:
#   - PostgreSQL 17 and Redis (Alpine's packages), InfluxDB 2 (copied from
#     the official image) and supervisord, so the three side containers
#     upstream runs live in the same one;
#   - one IceStore start script that runs PostgreSQL, Redis and InfluxDB 2 inside, and makes the admin password, SECRET_KEY_BASE and the InfluxDB token for this install.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM influxdb:2.10.3-alpine AS img-influx
FROM ghcr.io/solectrus/solectrus:1.4.1

USER 0:0
RUN apk add --no-cache postgresql17 postgresql17-contrib postgresql17-client supervisor setpriv openssl tzdata curl bash redis
COPY --from=img-influx /usr/local/bin/influxd /usr/local/bin/influx /usr/local/bin/

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/solectrus-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/solectrus-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="solectrus" \
      org.opencontainers.image.description="SOLECTRUS with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 3000 8086
STOPSIGNAL SIGTERM

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
