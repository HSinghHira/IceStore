# syntax=docker/dockerfile:1.7
#
# Srcbook publishes no image, only the npm package, so this image installs
# that package on Node's own image. Notebooks, settings and AI keys live in
# /root/.srcbook (the data folder); npm's cache for notebook packages lives in
# /root/.npm so it survives restarts too.
#
# The daily bumper (update-upstream.yml) moves the Node 22 tag below; the
# Srcbook release is the ARG.

# auto-update: keep-major
FROM node:22.24.0-alpine3.25

ARG SRCBOOK_VERSION=0.0.19
RUN npm install -g "srcbook@${SRCBOOK_VERSION}" \
 && npm cache clean --force \
 && mkdir -p /root/.srcbook /root/.npm

LABEL org.opencontainers.image.title="srcbook" \
      org.opencontainers.image.description="Srcbook TypeScript notebooks, installed from npm" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

ENV NODE_ENV=production
WORKDIR /root
EXPOSE 2150
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["srcbook", "start"]
