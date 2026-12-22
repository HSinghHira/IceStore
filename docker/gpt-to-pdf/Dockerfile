# syntax=docker/dockerfile:1.7
#
# GPT to PDF for IceStore, in one container. Upstream publishes no image and
# no releases, so this builds upstream's Dockerfile steps from one pinned
# commit of github.com/PrafulCodes/GPT-to-PDF (originally developed by Praful
# Mohite, Praful Attribution License), and adds what its hosted site uses
# beside it:
#
#   postgres  PostgreSQL 17 (upstream uses Neon PostgreSQL for its rate
#             limits and PDF counters; without it, PDF export is refused)
#   web       the Next.js server with headless Chromium for the PDFs
#   gateway   nginx on 8080, which tells the app each visitor's address
#             (upstream's rate limits are per visitor and refuse unknown ones)
#
# Changes for a home server, each checked with grep so a changed upstream
# file fails the build instead of shipping unpatched:
#   - no redirect of every page to https://www.gpttopdf.site (middleware.ts)
#   - no upgrade-insecure-requests in the CSP, so the page works over http
#   - no Google AdSense and Microsoft Clarity scripts in the layout
#   - the PDF counter starts at 0, not at the hosted site's count
#   - Debian's chromium instead of Puppeteer's download, so it also runs on
#     arm64 (Puppeteer has no linux-arm64 Chrome)
#
# To update, change GPTPDF_REF below (and x-casaos.version in the compose
# file), bump docker/gpt-to-pdf/VERSION and rebuild.

ARG GPTPDF_REF=78f1488bf0c7b1edbcb70a08e3d6d731e4c296f9

# Upstream builds on node:22-bookworm-slim and runs on debian:trixie-slim;
# this is Node 22 on trixie, pinned.
# auto-update: keep-major
FROM node:22.24.0-trixie-slim
ARG GPTPDF_REF

# Runtime packages from upstream's runtime stage (fonts, Chromium's
# libraries come with the chromium package), plus PostgreSQL, nginx and
# supervisord.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      ca-certificates openssl curl tzdata util-linux \
      chromium fonts-liberation fonts-noto-core fonts-noto-cjk fonts-noto-color-emoji \
      postgresql-17 postgresql-client-17 nginx supervisor; \
    rm -rf /var/lib/apt/lists/*; \
    rm -f /etc/nginx/sites-enabled/default; \
    test -x /usr/bin/chromium; \
    test -x /usr/lib/postgresql/17/bin/postgres

ENV NEXT_TELEMETRY_DISABLED=1 \
    TURBO_TELEMETRY_DISABLED=1 \
    PUPPETEER_SKIP_DOWNLOAD=true \
    PUPPETEER_SKIP_CHROME_DOWNLOAD=true \
    PUPPETEER_SKIP_CHROME_HEADLESS_SHELL_DOWNLOAD=true

ADD https://github.com/PrafulCodes/GPT-to-PDF/archive/${GPTPDF_REF}.tar.gz /tmp/gptpdf.tar.gz
RUN set -eux; \
    mkdir -p /src /opt/gpt-to-pdf/sql; \
    tar -xzf /tmp/gptpdf.tar.gz -C /src --strip-components=1; \
    cd /src; \
    # ---- home-server changes (see the top of this file) ----
    sed -i "s/if (host !== CANONICAL_HOST || protocol !== 'https') {/if (process.env.ICESTORE_CANONICAL_REDIRECT === '1' \&\& (host !== CANONICAL_HOST || protocol !== 'https')) {/" apps/web/middleware.ts; \
    grep -q "ICESTORE_CANONICAL_REDIRECT" apps/web/middleware.ts; \
    grep -q "'upgrade-insecure-requests'" apps/web/next.config.js; \
    sed -i "/'upgrade-insecure-requests'/d" apps/web/next.config.js; \
    if grep -q "upgrade-insecure-requests" apps/web/next.config.js; then exit 1; fi; \
    sed -i -e '/^ *<Script$/,/^ *\/>$/d' -e '/<Script id="clarity-analytics"/,/<\/Script>/d' apps/web/app/layout.tsx; \
    if grep -q "googlesyndication\|clarity" apps/web/app/layout.tsx; then exit 1; fi; \
    grep -q "VALUES (1, 33701, 38454008902, 0)" packages/db/sql/001_pdf_counters.sql; \
    sed -i "s/VALUES (1, 33701, 38454008902, 0)/VALUES (1, 0, 0, 0)/" packages/db/sql/001_pdf_counters.sql; \
    # ---- upstream's build stage ----
    npm ci --no-audit --no-fund; \
    npm run build -- --concurrency=1; \
    test -f apps/web/.next/standalone/apps/web/server.js; \
    # The database tables: Prisma's schema as SQL, then upstream's SQL files
    # (rate-limit function, counters). Applied by the web service on start.
    ( cd packages/db && DATABASE_URL=postgresql://build@127.0.0.1/build \
        npx prisma migrate diff --from-empty --to-schema-datamodel prisma/schema.prisma --script ) \
        > /opt/gpt-to-pdf/sql/000_schema.sql; \
    grep -q 'CREATE TABLE "ExportEvent"' /opt/gpt-to-pdf/sql/000_schema.sql; \
    cp packages/db/sql/*.sql /opt/gpt-to-pdf/sql/; \
    # ---- upstream's runtime stage ----
    mkdir -p /app; \
    cp -a apps/web/.next/standalone/. /app/; \
    cp -a apps/web/.next/static /app/apps/web/.next/static; \
    cp -a apps/web/public /app/apps/web/public; \
    cp LICENSE /app/LICENSE; \
    chown -R node:node /app; \
    cd /; rm -rf /src /tmp/gptpdf.tar.gz /root/.npm /root/.cache

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/gpt-to-pdf-svc
COPY chromium.sh /usr/local/bin/chromium-icestore
COPY icestore.sql /opt/gpt-to-pdf/sql/900_icestore.sql
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY nginx.conf /etc/nginx/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/gpt-to-pdf-svc \
      /usr/local/bin/chromium-icestore /usr/local/lib/icestore/credentials.sh

ENV NODE_ENV=production \
    HOME=/home/node \
    CHROME_PATH=/usr/local/bin/chromium-icestore \
    DEPLOYMENT_VERSION=${GPTPDF_REF}

LABEL org.opencontainers.image.title="gpt-to-pdf" \
      org.opencontainers.image.description="GPT to PDF, built from upstream source, with PostgreSQL and Chromium inside" \
      org.opencontainers.image.version="${GPTPDF_REF}" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/api/health || exit 1

WORKDIR /app/apps/web
ENTRYPOINT ["/usr/local/bin/icestore-init"]
