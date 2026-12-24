# syntax=docker/dockerfile:1.7
#
# Plausible Community Edition, as upstream ships it, plus:
#   - PostgreSQL 16 (same major as upstream's postgres:16-alpine) and
#     ClickHouse (the server binary from upstream's clickhouse-server image)
#     under supervisord, so the two database containers upstream runs live
#     in the same one;
#   - upstream's low-resource ClickHouse settings;
#   - one IceStore start script that makes the database password and
#     SECRET_KEY_BASE for this install and keeps them in the data folder.
#
# The daily bumper (update-upstream.yml) moves the tag below.

# ClickHouse, the event store upstream runs as its own container. Same
# release line as upstream's compose (clickhouse-server:24.12-alpine); only
# its server binary, its glibc and its default config are copied in below.
# auto-update: hold
FROM clickhouse/clickhouse-server:24.12.6.70-alpine AS img-clickhouse

FROM ghcr.io/plausible/community-edition:v3.2.2

USER root
RUN apk add --no-cache bash setpriv openssl curl ca-certificates tzdata supervisor postgresql16 postgresql16-client postgresql16-contrib
COPY --from=img-clickhouse /usr/bin/clickhouse /usr/bin/clickhouse
# The ClickHouse binary needs glibc; its image keeps one in /lib next to musl. It is started through that loader (svc.sh).
COPY --from=img-clickhouse /lib/ /opt/clickhouse/lib/
COPY --from=img-clickhouse /etc/clickhouse-server/ /etc/clickhouse-server/
COPY icestore-clickhouse.xml /etc/clickhouse-server/config.d/icestore.xml
COPY icestore-clickhouse-users.xml /etc/clickhouse-server/users.d/icestore.xml
RUN addgroup -S clickhouse && adduser -S -H -G clickhouse clickhouse && /opt/clickhouse/lib/ld-2.*.so --library-path /opt/clickhouse/lib /usr/bin/clickhouse server --version

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/plausible-svc
COPY supervisord.conf /etc/icestore-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/plausible-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="plausible" \
      org.opencontainers.image.description="Plausible Community Edition with PostgreSQL, ClickHouse and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
