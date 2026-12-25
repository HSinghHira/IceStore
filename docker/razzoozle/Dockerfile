# syntax=docker/dockerfile:1.7
#
# Razzoozle for IceStore, in one container: the Rust game server with the
# web app built in (as upstream's rust/Dockerfile builds them) and
# PostgreSQL 17, started by supervisord. Upstream publishes no image, and its
# last release tag (v3.0.0, July 2026) is far behind the code it runs, so
# the source is one pinned commit.
#
# To update, change RAZZOOZLE_REF below (and x-casaos.version in the compose
# file), bump docker/razzoozle/VERSION and rebuild. Database migrations run
# on every start (`razzoozle-server migrate`).

ARG RAZZOOZLE_REF=ee6e07c45d399a50bcb9eba51c6e5adac0162aed

# auto-update: keep-major
FROM node:25.9.0-alpine AS img-node
# rust/rust-toolchain.toml pins 1.96.1; a newer image would download it anyway.
# auto-update: hold
FROM rust:1.96.1-bookworm AS img-rust

# ---- the web app (upstream's "webbuilder" stage) ----
FROM img-node AS webbuilder
ARG RAZZOOZLE_REF
ADD https://github.com/joehomeskillet/Razzoozle/archive/${RAZZOOZLE_REF}.tar.gz /tmp/src.tar.gz
WORKDIR /build
RUN set -eux; \
    tar -xzf /tmp/src.tar.gz -C /build --strip-components=1; \
    rm /tmp/src.tar.gz; \
    # The web app opens its live connection at /_rust/socket.io/, a path
    # upstream's Caddy proxy strips back to /socket.io/. This image has no
    # proxy, so point it at the Rust server's own /socket.io/ path, or every
    # page shows "Connection lost".
    sed -i 's|"/_rust/socket.io/"|"/socket.io/"|' packages/web/src/features/game/contexts/socket-context.tsx; \
    grep -q 'rust" ? "/socket.io/"' packages/web/src/features/game/contexts/socket-context.tsx; \
    npm install -g pnpm@11.5.1; \
    pnpm install --frozen-lockfile; \
    cd packages/web; \
    VITE_DEFAULT_BACKEND=rust pnpm build; \
    test -f dist/index.html

# ---- the game server (upstream's "builder" stage) ----
FROM img-rust AS builder
ARG RAZZOOZLE_REF
RUN apt-get update && apt-get install -y --no-install-recommends mold && rm -rf /var/lib/apt/lists/*
ADD https://github.com/joehomeskillet/Razzoozle/archive/${RAZZOOZLE_REF}.tar.gz /tmp/src.tar.gz
WORKDIR /build
RUN set -eux; \
    tar -xzf /tmp/src.tar.gz -C /build --strip-components=1; \
    rm /tmp/src.tar.gz; \
    cd rust; \
    cargo build --release -p razzoozle-server; \
    cp target/release/razzoozle-server /razzoozle-server; \
    rm -rf target

# ---- the final image ----
# auto-update: keep-major
FROM debian:13.8-slim

ENV DEBIAN_FRONTEND=noninteractive
RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    mkdir -p /etc/postgresql-common; echo 'create_main_cluster = false' > /etc/postgresql-common/createcluster.conf; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        postgresql-17 supervisor util-linux procps openssl curl ca-certificates tzdata; \
    rm -rf /var/lib/apt/lists/*; \
    useradd -r -u 10001 -m appuser

COPY --from=builder /razzoozle-server /usr/local/bin/razzoozle-server
COPY --from=webbuilder /build/packages/web/dist /app/web

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/razzoozle-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/razzoozle-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="razzoozle" \
      org.opencontainers.image.description="Razzoozle (game server, web app and PostgreSQL) in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV PORT=3020 CONFIG_PATH=/data/config WEB_DIST=/app/web
EXPOSE 3020

HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:3020/healthz || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
