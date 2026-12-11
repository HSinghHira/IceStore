# syntax=docker/dockerfile:1.7
#
# Haraka v4 (haraka/Haraka, the v4 branch) for IceStore. Haraka v4 is the
# whole mail suite in one Node process: SMTP (25, 587, 465), IMAP (143, 993),
# and on 443 the webmail, the admin UI, JMAP and CalDAV/CardDAV. Upstream
# publishes no image yet; this one builds it from the release tag the way
# upstream's packages/kernel/bundle/docker/Dockerfile does, in one stage.
# The start script gives /data to the `node` user, then runs upstream's own
# entrypoint as that user (quickstart on the first start, then the server).
#
# amd64 only: under QEMU the arm64 build's own load check rejects the
# compiled packages ("Illegal continue statement").
#
# To update, change HARAKA_REF below (and x-casaos.version in the compose
# file), bump docker/haraka/VERSION and rebuild.

ARG HARAKA_REF=v4.0.0-alpha.1

FROM node:26.15.0-slim
ARG HARAKA_REF

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends util-linux ca-certificates tzdata; \
    rm -rf /var/lib/apt/lists/*

ADD https://github.com/haraka/Haraka/archive/refs/tags/${HARAKA_REF}.tar.gz /tmp/haraka.tar.gz
WORKDIR /app
# npm run build compiles every workspace package to dist/ and the browser apps
# to ui-dist/; dist-stage points exports/bin at dist/*.js and drops src/.
RUN set -eux; \
    tar -xzf /tmp/haraka.tar.gz --strip-components=1 -C /app; \
    rm /tmp/haraka.tar.gz; \
    cp packages/kernel/bundle/docker/entrypoint.sh /usr/local/bin/haraka-entrypoint; \
    chmod +x /usr/local/bin/haraka-entrypoint; \
    npm ci --no-audit --no-fund; \
    npm run build; \
    node tools/dist-stage.ts; \
    npm prune --omit=dev --no-audit --no-fund; \
    rm -rf tools tsconfig.json tsconfig.build.json docs bench conformance examples test coverage; \
    npm cache clean --force; \
    mkdir -p /data; chown node:node /data

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="haraka" \
      org.opencontainers.image.description="Haraka v4 mail suite (SMTP, IMAP, webmail, admin) built from the release tag" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV NODE_ENV=production AIO_CRED_FILE=/tmp/icestore-credentials CRED_DELAY=30
VOLUME ["/data"]
EXPOSE 25 587 465 143 993 443
HEALTHCHECK --interval=30s --timeout=5s --start-period=120s CMD ["node", "-e", "require('node:https').get({ host: '127.0.0.1', path: '/api/v1/livez', rejectUnauthorized: false }, (r) => process.exit(r.statusCode === 200 ? 0 : 1)).on('error', () => process.exit(1))"]
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/local/bin/haraka-entrypoint"]
