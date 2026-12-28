# syntax=docker/dockerfile:1.7
#
# Medusa: Medusa's starter project (medusa-starter-default) with every
# @medusajs package at the version below, built at image build time, plus:
#   - PostgreSQL 17 and Redis (Debian's packages) and supervisord, so the
#     database and Redis upstream runs as other containers live in this one;
#   - one IceStore start script that makes the JWT and cookie secrets for
#     this install, sets up the demo store on the first start and makes the
#     first admin user with a password for this install.
# medusa-config.ts also reads COOKIE_SECURE (default false), so the admin
# dashboard can sign in over plain http.
#
# The daily bumper (update-upstream.yml) moves the Node tag below.

# auto-update: keep-major
FROM node:24.24.0-trixie-slim

ARG MEDUSA_VERSION=2.25.6
ARG STARTER_REF=master
RUN mkdir -p /etc/postgresql-common/createcluster.d \
 && echo "create_main_cluster = false" > /etc/postgresql-common/createcluster.d/icestore.conf \
 && apt-get update \
 && apt-get install -y --no-install-recommends postgresql-17 supervisor util-linux openssl tzdata curl bash ca-certificates redis-server \
 && rm -rf /var/lib/apt/lists/*
COPY medusa-config.ts /tmp/medusa-config.ts
RUN mkdir -p /srv/medusa && cd /srv/medusa \
 && curl -fsSL "https://codeload.github.com/medusajs/medusa-starter-default/tar.gz/refs/heads/${STARTER_REF}" \
      | tar xz --strip-components=1 \
 && rm -rf .yarn .yarnrc.yml yarn.lock integration-tests .github \
 && for p in admin-sdk cli framework medusa test-utils; do npm pkg set "dependencies.@medusajs/$p=${MEDUSA_VERSION}"; done \
 && npm pkg delete devDependencies.@medusajs/test-utils \
 && npm pkg set devDependencies.react=^19.3.1 devDependencies.react-dom=^19.3.1 \
      devDependencies.@types/react=^19 devDependencies.@types/react-dom=^19 \
 && cp /tmp/medusa-config.ts medusa-config.ts \
 && npm install --no-audit --no-fund \
 && npx medusa build \
 && cd .medusa/server \
 && npm install --omit=dev --no-audit --no-fund \
 && ln -s /data/uploads static \
 && cd /srv/medusa && rm -rf node_modules /root/.npm /tmp/* \
 && chown -R node:node /srv/medusa

COPY run.sh /usr/local/bin/medusajs-run
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/medusajs-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/medusajs-run /usr/local/bin/icestore-init /usr/local/bin/medusajs-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="medusajs" \
      org.opencontainers.image.description="Medusa with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 9000
STOPSIGNAL SIGTERM

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
