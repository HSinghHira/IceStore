# syntax=docker/dockerfile:1.7
#
# BitMappery for IceStore.
#
# BitMappery is a browser-only image editor (everything runs in the
# browser; files are opened from and saved to your own computer). Upstream
# publishes no image and its Dockerfile runs the Vite dev server, so this
# image builds one release tag of github.com/igorski/bitmappery with
# `vite build` and serves the static files with nginx.
#
# To update, change BITMAPPERY_REF below (and x-casaos.version in the
# compose file), bump docker/bitmappery/VERSION and rebuild.

ARG BITMAPPERY_REF=1.2.0

FROM nginx:1.31.11-alpine
ARG BITMAPPERY_REF

# Node only for the build; removed again in the same layer.
COPY --from=node:24.24.0-alpine /usr/local/bin/node /usr/local/bin/node
COPY --from=node:24.24.0-alpine /usr/local/lib/node_modules /usr/local/lib/node_modules

ADD https://github.com/igorski/bitmappery/archive/refs/tags/${BITMAPPERY_REF}.tar.gz /tmp/src.tar.gz
RUN set -eux; \
    apk add --no-cache libstdc++; \
    ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm; \
    mkdir -p /tmp/src; \
    tar -xzf /tmp/src.tar.gz -C /tmp/src --strip-components=1; \
    cd /tmp/src; \
    npm ci --no-audit --no-fund --ignore-scripts; \
    npx vite build; \
    test -f dist/index.html; \
    rm -rf /usr/share/nginx/html/*; \
    cp -a dist/. /usr/share/nginx/html/; \
    cp LICENSE /usr/share/nginx/html/LICENSE.txt; \
    cd /; \
    rm -rf /tmp/src /tmp/src.tar.gz /root/.npm /usr/local/lib/node_modules /usr/local/bin/node /usr/local/bin/npm; \
    apk del libstdc++

COPY nginx.conf /etc/nginx/conf.d/default.conf

LABEL org.opencontainers.image.title="bitmappery" \
      org.opencontainers.image.description="BitMappery browser image editor, built from upstream source and served by nginx" \
      org.opencontainers.image.version="${BITMAPPERY_REF}" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -q --spider http://127.0.0.1/ || exit 1

# upstream nginx image's own entrypoint and command
ENTRYPOINT ["/docker-entrypoint.sh"]
CMD ["nginx", "-g", "daemon off;"]
