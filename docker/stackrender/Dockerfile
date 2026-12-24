# syntax=docker/dockerfile:1.7
#
# StackRender for IceStore.
#
# Upstream publishes no image, so it is built here from one release tag of
# github.com/stackrender/stackrender, the way upstream's Dockerfile does it:
# `npm install` and `npm run build` (Vite) in a Node 20 stage, then the
# static files and upstream's nginx.conf in nginx. It is a browser-only app:
# diagrams are kept in the browser (IndexedDB), there is no server side.
#
# To update, change STACKRENDER_REF below (and x-casaos.version in the
# compose file), bump docker/stackrender/VERSION and rebuild.

ARG STACKRENDER_REF=v1.4.0

# Node 20 is the major upstream's Dockerfile builds with.
# auto-update: keep-major
FROM node:20.20.2-bookworm-slim AS img-node

FROM img-node AS build
ARG STACKRENDER_REF
ADD https://github.com/stackrender/stackrender/archive/refs/tags/${STACKRENDER_REF}.tar.gz /tmp/src.tar.gz
WORKDIR /app
ENV NODE_OPTIONS=--max-old-space-size=4096
RUN set -eux; \
    tar -xzf /tmp/src.tar.gz -C /app --strip-components=1; \
    npm install --no-audit --no-fund; \
    npm run build; \
    test -f dist/index.html

FROM nginx:1.31.11-alpine
ARG STACKRENDER_REF
COPY --from=build /app/dist /usr/share/nginx/html
COPY --from=build /app/nginx.conf /etc/nginx/conf.d/default.conf

LABEL org.opencontainers.image.title="stackrender" \
      org.opencontainers.image.description="StackRender database schema designer, built from upstream source" \
      org.opencontainers.image.version="${STACKRENDER_REF}" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
HEALTHCHECK --interval=30s --timeout=10s --start-period=20s --retries=3 \
  CMD wget -q --spider http://127.0.0.1/ || exit 1

# nginx's own entrypoint (it only prepares the config, then runs nginx).
ENTRYPOINT ["/docker-entrypoint.sh"]
CMD ["nginx", "-g", "daemon off;"]
