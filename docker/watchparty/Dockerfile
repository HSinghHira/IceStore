# syntax=docker/dockerfile:1.7
#
# WatchParty for IceStore. Upstream publishes no image and no releases, so
# this runs upstream's Dockerfile steps on one pinned commit of
# github.com/howardchung/watchparty, plus one start script that drops the
# blank settings ZimaOS passes (upstream reads "" as a real value, so a blank
# PORT or HOST would break it).
#
# Built with VITE_FIREBASE_CONFIG empty: upstream's own default is the
# hosted watchparty.me Firebase project, and empty means "no sign-in, every
# feature open", as upstream's .env.example says.
#
# To update, change WATCHPARTY_REF below (and x-casaos.version in the compose
# file), bump docker/watchparty/VERSION and rebuild.

ARG WATCHPARTY_REF=24f23f1a2b3a2fb60fd16e359339106c39c6ef9f

# Same base as upstream's Dockerfile (node:24-alpine), pinned.
# auto-update: keep-major
FROM node:24.24.0-alpine3.25
ARG WATCHPARTY_REF

ADD https://github.com/howardchung/watchparty/archive/${WATCHPARTY_REF}.tar.gz /tmp/watchparty.tar.gz
WORKDIR /usr/src
RUN set -eux; \
    tar -xzf /tmp/watchparty.tar.gz -C /usr/src --strip-components=1; \
    rm /tmp/watchparty.tar.gz; \
    npm install --no-audit --no-fund; \
    VITE_FIREBASE_CONFIG= npm run build; \
    test -f build/index.html; \
    npm cache clean --force

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

ENV NODE_ENV=production PORT=8080 HOST=0.0.0.0
EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
    CMD wget -q -O /dev/null -T 3 http://127.0.0.1:8080/ || exit 1

LABEL org.opencontainers.image.title="watchparty" \
      org.opencontainers.image.description="WatchParty, built from upstream source, with no sign-in needed" \
      org.opencontainers.image.version="${WATCHPARTY_REF}" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["node", "server/server.ts"]
