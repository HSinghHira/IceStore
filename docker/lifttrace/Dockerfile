# syntax=docker/dockerfile:1.7
#
# LiftTrace for IceStore. Upstream's images only have moving tags (latest,
# dev), so this builds one release with upstream's own Dockerfile steps
# (Svelte frontend, then the Express server on node 20 alpine), and adds a
# start script that makes this install's JWT_SECRET (upstream refuses to
# start in production without one) and keeps it in /data/db.
#
# To update LiftTrace, change LIFTTRACE_VERSION below and x-casaos.version
# in the compose file, and raise docker/lifttrace/VERSION.

ARG LIFTTRACE_VERSION=v1.4.0

# auto-update: keep-major
FROM node:20.20.2-alpine AS img-node

FROM img-node AS src
ARG LIFTTRACE_VERSION
ADD https://github.com/TraceApps/lifttrace/archive/refs/tags/${LIFTTRACE_VERSION}.tar.gz /tmp/src.tar.gz
RUN mkdir /src && tar -xzf /tmp/src.tar.gz -C /src --strip-components=1

FROM --platform=$BUILDPLATFORM node:20.20.2-alpine AS img-node-build

FROM img-node-build AS build
WORKDIR /app
COPY --from=src /src/ ./
RUN npm install && npm run build

# auto-update: keep-major
FROM node:20.20.2-alpine
ARG LIFTTRACE_VERSION
RUN apk add --no-cache python3 make g++ openssl
WORKDIR /app
COPY --from=src /src/server/package.json /src/server/package-lock.json* ./
RUN npm install --omit=dev && apk del make g++
COPY --from=src /src/server/docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
COPY --from=src /src/server/ .
COPY --from=src /src/src/lib/exercise-sources/ /src/lib/exercise-sources/
COPY --from=build /app/dist ./dist
COPY --from=build /app/package.json ./package.json
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/docker-entrypoint.sh /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

ENV NODE_ENV=production \
    PORT=3002 \
    DB_PATH=/data/db/lifttrace.db \
    UPLOADS_PATH=/data/uploads \
    TRACEAPPS_APP_VERSION=${LIFTTRACE_VERSION}

LABEL org.opencontainers.image.title="lifttrace" \
      org.opencontainers.image.description="LiftTrace built from a release, with a per-install JWT secret" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 3002
HEALTHCHECK --interval=30s --timeout=10s --start-period=90s --retries=5 \
  CMD wget -q -O /dev/null -T 8 http://127.0.0.1:3002/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["node", "index.js"]
