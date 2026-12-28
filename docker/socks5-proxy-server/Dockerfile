# syntax=docker/dockerfile:1.7
#
# SOCKS5 Proxy Server has no published image. This builds the proxy from the
# release source the way upstream's Dockerfile does (Node 24), adds Redis
# (upstream runs it as a second container) and one IceStore start script that
# creates the first proxy user with a per-install password.

ARG SOCKS5_VERSION=1.20.0

# auto-update: keep-major
FROM node:24.24.0-trixie-slim
ARG SOCKS5_VERSION

RUN apt-get update \
 && apt-get install -y --no-install-recommends redis-server git ca-certificates python3 make g++ \
 && rm -rf /var/lib/apt/lists/*
ADD https://codeload.github.com/nskondratev/socks5-proxy-server/tar.gz/refs/tags/v${SOCKS5_VERSION} /tmp/src.tgz
RUN mkdir -p /tmp/src && tar -xzf /tmp/src.tgz -C /tmp/src --strip-components=1 \
 && mv /tmp/src/proxy /app && rm -rf /tmp/src /tmp/src.tgz \
 && cd /app && npm install --omit=dev --no-audit --no-fund \
 && apt-get purge -y python3 make g++ && apt-get autoremove -y
COPY icestore-adduser.mjs /app/scripts/icestore-adduser.mjs
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="socks5-proxy-server" \
      org.opencontainers.image.description="SOCKS5 proxy server ${SOCKS5_VERSION} with Redis inside and a per-install first user" \
      org.opencontainers.image.version="${SOCKS5_VERSION}" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /app
ENV APP_PORT=1080
EXPOSE 1080
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["node", "app.js"]
