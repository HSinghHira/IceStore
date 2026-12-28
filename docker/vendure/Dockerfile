# syntax=docker/dockerfile:1.7
#
# Vendure: a new Vendure server project (SQLite, dashboard, job worker),
# made with Vendure's own project creator (@vendure/create --ci) at build
# time and built for production. The start script keeps the database,
# product images, email templates and .env in /data, and gives every install
# its own superadmin password and cookie secret.
#
# The daily bumper (update-upstream.yml) moves the Node tag below.

# auto-update: keep-major
FROM node:24.24.0-trixie-slim

ARG VENDURE_VERSION=3.9.0
RUN apt-get update \
 && apt-get install -y --no-install-recommends openssl ca-certificates python3 make g++ \
 && cd /usr/src \
 && npx --yes "@vendure/create@${VENDURE_VERSION}" app --ci --use-npm \
 && cd /usr/src/app \
 && rm -f .env vendure.sqlite \
 && sed -i "s#path.join(__dirname, '../vendure.sqlite')#'/data/vendure.sqlite'#" src/vendure-config.ts \
 && sed -i "s#assetUrlPrefix: IS_DEV ? undefined : 'https://www.my-shop.com/assets/'#assetUrlPrefix: process.env.ASSET_URL_PREFIX || undefined#" src/vendure-config.ts \
 && sed -i "s#path.join(__dirname, '../static/#path.join('/data/static/#g" src/vendure-config.ts \
 && grep -q "'/data/vendure.sqlite'" src/vendure-config.ts \
 && grep -q "ASSET_URL_PREFIX" src/vendure-config.ts \
 && NODE_ENV=production npm run build \
 && cp -a static /usr/src/static-default \
 && npm cache clean --force \
 && apt-get purge -y --auto-remove python3 make g++ \
 && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="vendure" \
      org.opencontainers.image.description="Vendure server with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV NODE_ENV=production APP_ENV=production VENDURE_DISABLE_TELEMETRY=true
WORKDIR /usr/src/app
EXPOSE 3000
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["npm", "run", "start"]
