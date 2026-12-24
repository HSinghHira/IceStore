# syntax=docker/dockerfile:1.7
#
# Rybbit all-in-one. CI runs ../_common/capture-meta.sh first (it fills ./meta).
# Shared files come from docker/_common, so build with:
#   docker buildx build --build-context common=docker/_common docker/rybbit
# To bump a version, change the tag on a FROM line below and rebuild.
#
# Services inside (from upstream's docker-compose.yml):
#   postgres    built-in (PGDG postgresql-17, same major as upstream's postgres:17.4)
#   redis       built-in (sessions and counters, password, AOF and noeviction like upstream)
#   clickhouse  chroot   (the event store, upstream's image and config)
#   backend     chroot   (runs the database migrations first, then the API on 3001)
#   client      chroot   (the Next.js web app, on 3002)
#   gateway     built-in (nginx on 8080, upstream's Caddyfile: /api/ and
#               /.well-known/ to the backend, the rest to the web app)

FROM ghcr.io/rybbit-io/rybbit-backend:v2.10.0 AS img-backend
FROM ghcr.io/rybbit-io/rybbit-client:v2.10.0 AS img-client
# Same ClickHouse as upstream's compose. A new ClickHouse release can change
# how Rybbit's queries behave, so it moves only when upstream moves it.
# auto-update: hold
FROM clickhouse/clickhouse-server:26.3.62.3 AS img-clickhouse

FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    mkdir -p /etc/postgresql-common; echo 'create_main_cluster = false' > /etc/postgresql-common/createcluster.conf; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl gnupg; \
    install -d /usr/share/keyrings; \
    curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc | gpg --dearmor -o /usr/share/keyrings/pgdg.gpg; \
    echo "deb [signed-by=/usr/share/keyrings/pgdg.gpg] https://apt.postgresql.org/pub/repos/apt trixie-pgdg main" > /etc/apt/sources.list.d/pgdg.list; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        postgresql-17 redis-server nginx supervisor jq util-linux procps openssl tzdata; \
    rm -rf /var/lib/apt/lists/*

# Chroot services: the whole upstream filesystem, one folder each.
COPY --from=img-backend / /opt/rootfs/backend/
COPY --from=img-client / /opt/rootfs/client/
COPY --from=img-clickhouse / /opt/rootfs/clickhouse/

# Upstream's production backend always marks the sign-in cookie Secure (and
# SameSite=None), which browsers drop on a plain http address. Make both
# follow ICESTORE_INSECURE_COOKIES, which aio-init sets only when PUBLIC_URL
# is http. The grep stops the build if upstream changes these lines.
RUN set -eux; \
    f=/opt/rootfs/backend/app/dist/lib/auth.js; \
    grep -q 'useSecureCookies: process.env.NODE_ENV === "production"' "$f"; \
    grep -q 'sameSite: process.env.NODE_ENV === "production" ? "none" : "lax"' "$f"; \
    sed -i \
      -e 's/useSecureCookies: process.env.NODE_ENV === "production"/useSecureCookies: process.env.NODE_ENV === "production" \&\& process.env.ICESTORE_INSECURE_COOKIES !== "1"/' \
      -e 's/sameSite: process.env.NODE_ENV === "production" ? "none" : "lax"/sameSite: process.env.NODE_ENV === "production" \&\& process.env.ICESTORE_INSECURE_COOKIES !== "1" ? "none" : "lax"/' \
      "$f"; \
    grep -q 'ICESTORE_INSECURE_COOKIES' "$f"

# Upstream's ClickHouse settings, which its compose file mounts as configs.
COPY clickhouse-config.xml /opt/rootfs/clickhouse/etc/clickhouse-server/config.d/rybbit-config.xml
COPY clickhouse-user-config.xml /opt/rootfs/clickhouse/etc/clickhouse-server/users.d/rybbit-user-config.xml

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="rybbit" \
      org.opencontainers.image.description="Rybbit web analytics in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/api/health || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
