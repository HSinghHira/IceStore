# syntax=docker/dockerfile:1.7
#
# Quizz for IceStore: one Node server with a SQLite file, built the way
# upstream's Dockerfile builds it, from one pinned commit. Upstream's
# published ghcr.io/lawndlwd/quizz image is from March 2026 and fails to
# start (its sqlite3 native module is missing), and the repo has no release
# tags. Plus one IceStore start script that makes this install's JWT_SECRET
# and admin password (upstream refuses to start without a strong
# JWT_SECRET) and shows the login in the CREDENTIALS box.
#
# To update, change QUIZZ_REF below (and x-casaos.version in the compose
# file), bump docker/quizz/VERSION and rebuild.

ARG QUIZZ_REF=c3e013ece450e07d6e69e0fca217432fdf2fa20c

# auto-update: keep-major
FROM node:22.24.0-bookworm-slim
ARG QUIZZ_REF
ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends python3 make g++ openssl curl ca-certificates tzdata; \
    rm -rf /var/lib/apt/lists/*; \
    corepack enable; corepack prepare pnpm@10.29.2 --activate

# ---- upstream's Dockerfile, from the pinned commit ----
ADD https://github.com/Lawndlwd/quizz/archive/${QUIZZ_REF}.tar.gz /tmp/quizz.tar.gz
WORKDIR /app
RUN set -eux; \
    tar -xzf /tmp/quizz.tar.gz -C /app --strip-components=1; \
    rm -f /tmp/quizz.tar.gz quizz-nouveautes.mp4; \
    rm -rf .github/media; \
    pnpm install --frozen-lockfile; \
    cd /app/node_modules/.pnpm/sqlite3@*/node_modules/sqlite3 && npm rebuild --build-from-source; \
    cd /app && pnpm build; \
    test -f /app/server/dist/index.js; \
    test -f /app/client/dist/index.html; \
    rm -rf /root/.cache /root/.npm /root/.local/share/pnpm/store

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="quizz" \
      org.opencontainers.image.description="Quizz with a per-install JWT secret and admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV DATA_DIR=/data NODE_ENV=production
EXPOSE 3000

# Upstream's CMD is `pnpm --filter server start`, which is `node dist/index.js`
# in server/ (the server finds the web app at ../client/dist).
WORKDIR /app/server
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["node", "dist/index.js"]
