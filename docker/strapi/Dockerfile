# syntax=docker/dockerfile:1.7
#
# Strapi, the headless CMS: a new Strapi project (TypeScript, SQLite) made
# with create-strapi at build time, copied into the data folder on the first
# start with secrets made for this install, and run in development mode so
# content types can be built in the admin panel.
#
# The daily bumper (update-upstream.yml) moves the Node tag below.

# auto-update: keep-major
FROM node:22.24.0-trixie-slim

ARG STRAPI_VERSION=5.68.0
RUN apt-get update \
 && apt-get install -y --no-install-recommends openssl ca-certificates \
 && rm -rf /var/lib/apt/lists/* \
 && cd /usr/src \
 && npx --yes "create-strapi@${STRAPI_VERSION}" app --no-run --skip-cloud --dbclient sqlite \
      --typescript --use-npm --no-example --no-git-init --install \
 && cd /usr/src/app \
 && rm -f .env \
 && npm cache clean --force

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="strapi" \
      org.opencontainers.image.description="Strapi with a new project and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV STRAPI_TELEMETRY_DISABLED=true
WORKDIR /srv/app
EXPOSE 1337
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["npm", "run", "develop"]
