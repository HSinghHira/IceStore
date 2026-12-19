# syntax=docker/dockerfile:1.7
#
# OpenCut (classic) for IceStore, in one container. Upstream publishes no
# image and no releases: its docker-compose.yml builds apps/web/Dockerfile
# from source and runs four services. This builds the same web app from one
# pinned commit of github.com/OpenCut-app/opencut-classic (the version
# upstream says to use today; github.com/OpenCut-app/OpenCut is a rewrite
# that is not ready yet) and runs upstream's other services beside it:
#
#   postgres  PostgreSQL 17 (upstream's compose uses postgres:17)
#   redis     Redis (upstream: redis:7-alpine)
#   srh       serverless-redis-http, the Upstash-style REST bridge the app
#             talks to Redis through, as the whole upstream image under
#             /opt/rootfs/srh, started with chroot
#   web       the Next.js server (bun apps/web/server.js, as upstream)
#   gateway   nginx on 8080 (http) and 8443 (https, self-signed): the
#             editor needs a secure page (https or localhost) to keep media
#             and to decode and encode video in the browser
#
# The pin is d6622dc (2 May 2026), not the archived repo's last commit:
# from a9b9cf6 on, upstream's own build stops with TypeScript errors
# (isShortcutKey, IndexedDBAdapter arguments), and the commits after it are
# refactors and docs only.
#
# To update, change OPENCUT_REF below (and x-casaos.version in the compose
# file), bump docker/opencut/VERSION and rebuild.

ARG OPENCUT_REF=d6622dc6b3523a5658cd512b44f15f7a66fd540c

FROM hiett/serverless-redis-http:0.0.10 AS img-srh

# The settings the SRH image starts with (its ENV), so it runs with exactly
# those, whatever a new release changes.
FROM img-srh AS env-srh
RUN env | grep -Ev '^(HOSTNAME|PWD|SHLVL|HOME|_)=' > /tmp/image.env

# auto-update: keep-major
FROM oven/bun:1.5.0-alpine
ARG OPENCUT_REF

RUN set -eux; \
    apk add --no-cache bash sed curl openssl tzdata setpriv coreutils \
      postgresql17 postgresql17-client redis nginx supervisor; \
    addgroup -S -g 1001 opencut; adduser -S -u 1001 -G opencut -h /app opencut

# ---- upstream's apps/web/Dockerfile (builder + runner), from the pinned commit ----
ADD https://github.com/OpenCut-app/opencut-classic/archive/${OPENCUT_REF}.tar.gz /tmp/opencut.tar.gz
RUN set -eux; \
    mkdir -p /tmp/src /build/apps /app; \
    tar -xzf /tmp/opencut.tar.gz -C /tmp/src --strip-components=1; \
    cp /tmp/src/package.json /tmp/src/bun.lock /tmp/src/turbo.json /build/; \
    cp -a /tmp/src/apps/web /build/apps/web; \
    cd /build; \
    bun install; \
    cd /build/apps/web; \
    # Build-time stubs, as upstream's Dockerfile sets them, so the settings
    # check passes. The real values are set on every start.
    NODE_ENV=production NEXT_TELEMETRY_DISABLED=1 \
    DATABASE_URL="postgresql://opencut:opencut@localhost:5432/opencut" \
    BETTER_AUTH_SECRET=build-time-secret \
    UPSTASH_REDIS_REST_URL=http://localhost:8079 \
    UPSTASH_REDIS_REST_TOKEN=example_token \
    NEXT_PUBLIC_SITE_URL=http://localhost:3000 \
    NEXT_PUBLIC_MARBLE_API_URL=https://api.marblecms.com \
    MARBLE_WORKSPACE_KEY=build-placeholder \
    FREESOUND_CLIENT_ID= FREESOUND_API_KEY= \
    bun run build; \
    cp -a .next/standalone/. /app/; \
    mkdir -p /app/apps/web/.next; \
    cp -a .next/static /app/apps/web/.next/static; \
    cp -a public /app/apps/web/public; \
    cd /; rm -rf /build /tmp/src /tmp/opencut.tar.gz /root/.bun/install/cache /root/.cache; \
    chown -R opencut:opencut /app

# ---- serverless-redis-http: the whole upstream image, run with chroot ----
COPY --from=img-srh / /opt/rootfs/srh/
COPY --from=env-srh /tmp/image.env /opt/icestore/srh.env

WORKDIR /app
ENV NODE_ENV=production NEXT_TELEMETRY_DISABLED=1

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/opencut-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY schema.sql /opt/icestore/schema.sql
COPY nginx.conf.tpl /etc/nginx/icestore.conf.tpl
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/opencut-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="opencut" \
      org.opencontainers.image.description="OpenCut video editor (classic), built from upstream source, with PostgreSQL, Redis and serverless-redis-http inside" \
      org.opencontainers.image.version="${OPENCUT_REF}" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080 8443
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/api/health || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
