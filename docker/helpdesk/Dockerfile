# syntax=docker/dockerfile:1.7
#
# HelpDesk (trevordotson07/HelpDesk) for IceStore, in one container. Upstream
# publishes no image: its compose file builds an API image and a web image
# from source and runs them next to PostgreSQL 18. This image builds both
# from one release tag, the way upstream's apps/api and apps/web Dockerfiles
# do, and runs:
#   - PostgreSQL 18 (PGDG, the version upstream's compose file uses),
#   - the NestJS API on 127.0.0.1:3000 (it runs its own migrations),
#   - nginx on 8080 serving the web app and proxying /api/ (upstream's
#     apps/web/nginx.conf),
# started by supervisord. One IceStore start script makes the setup token,
# the authenticator key and the database password once per install.
#
# To update, change HELPDESK_REF below (and x-casaos.version in the compose
# file), bump docker/helpdesk/VERSION and rebuild.

ARG HELPDESK_REF=v0.2.0-beta.1

# ---- upstream's apps/api and apps/web Dockerfiles, from the release tarball ----
# Built once on the runner's own platform and copied into each image: the
# output is plain JavaScript (no native modules), and Node 26 under QEMU
# crashes with "Illegal instruction" when the arm64 image builds it.
FROM --platform=$BUILDPLATFORM node:26.15.1-bookworm-slim AS img-node-build

FROM img-node-build AS build
ARG HELPDESK_REF
ADD https://github.com/trevordotson07/HelpDesk/archive/refs/tags/${HELPDESK_REF}.tar.gz /tmp/helpdesk.tar.gz
RUN set -eux; \
    mkdir -p /tmp/src; \
    tar -xzf /tmp/helpdesk.tar.gz -C /tmp/src --strip-components=1; \
    cd /tmp/src; \
    # Node 25+ ships without corepack: install the pnpm upstream's
    # package.json names (packageManager) with npm instead.
    npm install -g --no-audit --no-fund "$(node -p 'require("./package.json").packageManager.split("+")[0]')"; \
    pnpm --version; \
    export CI=true; \
    pnpm install --frozen-lockfile --ignore-scripts --filter @helpdesk/api... --filter @helpdesk/web...; \
    pnpm --filter @helpdesk/api build; \
    pnpm --filter @helpdesk/web build; \
    pnpm --filter @helpdesk/api --prod deploy --legacy /app/api; \
    test -f /app/api/dist/main.js; \
    test -f /app/api/migrations/001_initial_schema.sql; \
    mkdir -p /app/web; \
    cp -a apps/web/dist/. /app/web/; \
    test -f /app/web/index.html; \
    rm -rf /tmp/src /tmp/helpdesk.tar.gz /root/.cache /root/.local/share/pnpm; \
    chmod -R a+rX /app

FROM node:26.15.1-bookworm-slim
ARG HELPDESK_REF

# PostgreSQL's major version is pinned (18), so a newer Debian never changes
# the data format.
RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    mkdir -p /etc/postgresql-common; echo 'create_main_cluster = false' > /etc/postgresql-common/createcluster.conf; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl gnupg; \
    . /etc/os-release; \
    install -d /usr/share/keyrings; \
    curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc | gpg --dearmor -o /usr/share/keyrings/pgdg.gpg; \
    echo "deb [signed-by=/usr/share/keyrings/pgdg.gpg] https://apt.postgresql.org/pub/repos/apt ${VERSION_CODENAME}-pgdg main" > /etc/apt/sources.list.d/pgdg.list; \
    apt-get update; \
    apt-get install -y --no-install-recommends postgresql-18 nginx supervisor openssl util-linux procps tzdata; \
    rm -rf /var/lib/apt/lists/* /etc/nginx/sites-enabled/default

COPY --from=build /app /app

COPY nginx.conf /etc/nginx/conf.d/helpdesk.conf
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/helpdesk-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/helpdesk-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="helpdesk" \
      org.opencontainers.image.description="HelpDesk IT ticketing, built from upstream source, with PostgreSQL inside" \
      org.opencontainers.image.version="${HELPDESK_REF}" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV NODE_ENV=production AIO_CRED_FILE=/tmp/icestore-credentials
EXPOSE 8080
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:3000/api/health/ready || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
