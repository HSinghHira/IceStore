# syntax=docker/dockerfile:1.7
#
# Lottie Open Studio (lottie-tools) has no published image and no releases.
# This builds the web editor from a pinned upstream commit with Node, the way
# upstream's own Dockerfile does (with the site served at / instead of the
# GitHub Pages path), and serves the static files with nginx.

ARG LOTTIE_COMMIT=376321b4bb1dbca71543a41fb03287a4a93ad9bf

FROM node:26.15.1-alpine AS img-node

FROM img-node AS img-build
ARG LOTTIE_COMMIT
ADD https://codeload.github.com/marciogranzotto/lottie-tools/tar.gz/${LOTTIE_COMMIT} /tmp/src.tgz
RUN mkdir -p /src && tar -xzf /tmp/src.tgz -C /src --strip-components=1
WORKDIR /src/web-editor
RUN npm install --no-audit --no-fund && npx vite build --base=/

FROM nginx:1.31.11-alpine
COPY --from=img-build /src/web-editor/dist /usr/share/nginx/html
COPY --from=img-build /src/docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="lottie-tools" \
      org.opencontainers.image.description="Lottie Open Studio web editor built from source" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["nginx", "-g", "daemon off;"]
