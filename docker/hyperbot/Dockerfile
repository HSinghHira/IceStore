# syntax=docker/dockerfile:1.7
#
# HyperBot for IceStore, in one container: the Discord bot, its web dashboard,
# PostgreSQL 17 and Redis, started by supervisord. Upstream publishes no image
# and has no release tags, so the source is one pinned commit.
#
# To update:
#   1. change HYPERBOT_REF below (and x-casaos.version in the compose file)
#   2. remake package-lock.json from that commit's package.json (upstream
#      git-ignores its own):  npm install --package-lock-only --ignore-scripts
#   3. raise docker/hyperbot/VERSION
# The database schema is brought up to date on every start (prisma db push).

ARG HYPERBOT_REF=74a51b836219795d6ab2902d4d3e338aa0b322ef

# auto-update: keep-major
FROM node:22.24.0-trixie-slim AS img-node

# ---- build the bot and the dashboard (upstream's "builder" stage) ----
FROM img-node AS builder
ARG HYPERBOT_REF
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl openssl python3 && rm -rf /var/lib/apt/lists/*
ADD https://github.com/Totgocpro/HyperBot/archive/${HYPERBOT_REF}.tar.gz /tmp/src.tar.gz
WORKDIR /Application
COPY package-lock.json /tmp/package-lock.json
# yt-dlp is fetched below from its release page. The npm package would ask
# GitHub's API, which often answers "rate limit exceeded" on build machines.
ENV NEXT_TELEMETRY_DISABLED=1 YOUTUBE_DL_SKIP_DOWNLOAD=true
RUN set -eux; \
    tar -xzf /tmp/src.tar.gz -C /Application --strip-components=1; \
    cp /tmp/package-lock.json package-lock.json; \
    rm /tmp/src.tar.gz; \
    # Two places look only in the built-in plugin folder, so saving settings
    # of an imported plugin fails with "Plugin not found". Look in both.
    route='app/api/plugins/[botId]/[guildId]/route.ts'; \
    sed -i 's/ScanPluginManifests(PluginDirectory)/ScanAllPluginManifests()/' "$route" src/Bot/Main.ts; \
    sed -i 's/^import { ScanPluginManifests } from/import { ScanAllPluginManifests } from/' src/Bot/Main.ts; \
    [ "$(grep -c 'await ScanAllPluginManifests()' "$route")" = 3 ]; \
    grep -q 'await ScanAllPluginManifests()' src/Bot/Main.ts; \
    grep -q '^import { ScanAllPluginManifests }' src/Bot/Main.ts; \
    # The first admin is made before the first visit, so the sign-in page
    # skipped straight to "Configure first bot" without signing in, and adding
    # the bot failed with 401. Ask for the bot only once signed in, and check
    # again after signing in so the bot step still follows.
    status='app/api/auth/status/route.ts'; panel='src/Web/Components/LoginPanel.tsx'; \
    sed -i 's/NeedsBot: BotCount === 0 \&\& UserCount > 0,/NeedsBot: BotCount === 0 \&\& UserCount > 0 \&\& Boolean(User),/' "$status"; \
    grep -q 'UserCount > 0 && Boolean(User),' "$status"; \
    [ "$(grep -c '^    if (NeedsSetup) {$' "$panel")" = 1 ]; \
    sed -i 's/^    if (NeedsSetup) {$/    if (true) {/' "$panel"; \
    grep -q '^    if (true) {$' "$panel"; \
    npm ci --include=dev --no-audit --no-fund; \
    npm run build; \
    mkdir -p dist/Plugins; \
    cp -R Plugins/* dist/Plugins/; \
    test -f dist/src/Bot/Main.js; \
    test -f .next/BUILD_ID; \
    mkdir -p node_modules/youtube-dl-exec/bin; \
    curl -fsSL https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp -o node_modules/youtube-dl-exec/bin/yt-dlp; \
    chmod 755 node_modules/youtube-dl-exec/bin/yt-dlp; \
    node_modules/youtube-dl-exec/bin/yt-dlp --version; \
    rm -rf .next/cache; \
    # tables, columns and pinned password settings icestore-init relies on
    grep -q '^model DashboardUser {' prisma/schema.prisma; \
    grep -q 'PasswordIterations = 210000' src/Web/Password.ts

# ---- the final image ----
# auto-update: keep-major
FROM node:22.24.0-trixie-slim

ENV DEBIAN_FRONTEND=noninteractive
RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    mkdir -p /etc/postgresql-common; echo 'create_main_cluster = false' > /etc/postgresql-common/createcluster.conf; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        postgresql-17 redis-server supervisor util-linux procps openssl curl ca-certificates tzdata \
        ffmpeg python3 fontconfig fonts-dejavu-core fonts-liberation; \
    rm -rf /var/lib/apt/lists/*; \
    useradd -r -u 10001 -m appuser; \
    install -d -o appuser -g appuser /Application

WORKDIR /Application
# Owned by appuser: imported plugins may install npm packages here.
COPY --from=builder --chown=appuser:appuser /Application/package.json /Application/package-lock.json ./
COPY --from=builder --chown=appuser:appuser /Application/node_modules ./node_modules
COPY --from=builder --chown=appuser:appuser /Application/.next ./.next
COPY --from=builder --chown=appuser:appuser /Application/public ./public
COPY --from=builder --chown=appuser:appuser /Application/dist ./dist
COPY --from=builder --chown=appuser:appuser /Application/prisma ./prisma

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/hyperbot-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/hyperbot-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="hyperbot" \
      org.opencontainers.image.description="HyperBot (Discord bot, web dashboard, PostgreSQL and Redis) in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

# CUSTOM_PLUGIN_DIRECTORY must sit next to dist/Plugins. Plugins import
# "../../src/Core/BasePlugin.js", which upstream's default folder
# (/app/CustomPlugins) cannot find.
# NPM_CONFIG_INCLUDE=dev: importing a plugin runs `npm install`; without this
# npm would remove tsx and prisma, which the bot needs to start.
ENV NODE_ENV=production \
    NEXT_TELEMETRY_DISABLED=1 \
    NPM_CONFIG_INCLUDE=dev \
    YOUTUBE_DL_SKIP_DOWNLOAD=true \
    PLUGIN_DIRECTORY=dist/Plugins \
    CUSTOM_PLUGIN_DIRECTORY=/Application/dist/CustomPlugins
EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:3000/api/auth/status || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
