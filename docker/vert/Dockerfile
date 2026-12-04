# syntax=docker/dockerfile:1.7
#
# VERT + vertd for IceStore, in one container:
#   vertd   VERT's video conversion server (upstream image, the base below)
#   nginx   serves the VERT web app on / and sends /vertd/ to vertd, on
#           http (80) and https (443, a self-signed certificate made on
#           first start, or your own in /certs)
# so video conversion stays on your own server instead of vertd.vert.sh.
#
# Upstream VERT publishes only a moving `latest` image, and its vertd address
# is fixed when the web app is built, so the web app is built here from one
# pinned commit. vertd only publishes sha-<commit> tags, so neither part is
# bumped by the daily updater.
#
# To update: change VERT_REF below and/or the vertd FROM tag (and
# x-casaos.version in Apps/vert/docker-compose.yml), bump docker/vert/VERSION.

ARG VERT_REF=5f014fb6fc9fadf17ac226741dd25058a6092c96

# auto-update: keep-major
FROM oven/bun:1.4.5 AS img-bun

# ---- the VERT web app, built from the pinned commit ----
FROM img-bun AS vert-build
ARG VERT_REF
ADD https://github.com/VERT-sh/VERT/archive/${VERT_REF}.tar.gz /tmp/vert.tar.gz
WORKDIR /app
RUN set -eux; \
    tar -xzf /tmp/vert.tar.gz -C /app --strip-components=1; \
    rm /tmp/vert.tar.gz; \
    # Default vertd address: <the address the page was opened from>/vertd, so
    # one image works on any IP, domain or https proxy. The build fails here if
    # upstream moves this line, so an update never ships a VERT pointing nowhere.
    f=src/lib/sections/settings/index.svelte.ts; \
    grep -q 'vertdURL: PUB_VERTD_URL,' "$f"; \
    sed -i 's|vertdURL: PUB_VERTD_URL,|vertdURL: typeof location !== "undefined" ? location.origin + "/vertd" : PUB_VERTD_URL,|' "$f"; \
    grep -q 'location.origin + "/vertd"' "$f"
# PUB_VERTD_URL only has to differ from https://vertd.vert.sh so VERT picks
# the "custom" server by default; the address itself comes from the patch above.
# Failure blocks hash files with WebCrypto, which needs https: off.
ENV PUB_ENV=production \
    PUB_HOSTNAME= \
    PUB_PLAUSIBLE_URL= \
    PUB_VERTD_URL=http://localhost/vertd \
    PUB_DISABLE_ALL_EXTERNAL_REQUESTS=false \
    PUB_DISABLE_FAILURE_BLOCKS=true \
    PUB_DONATION_URL=https://donations.vert.sh \
    PUB_STRIPE_KEY=pk_live_51TlrPaFTPjkhEGBSu5Kwy5jJQYxcX5yUUHXiH5g7Xzvb0NKzDqbooc126HjlW35uUkfAgQN2ruEoCuyQynoxpKaA00ojFgQ116 \
    SOURCE_COMMIT=${VERT_REF}
RUN bun install && bun run build && test -f build/index.html

# ---- the final image: upstream vertd plus nginx and supervisord ----
FROM ghcr.io/vert-sh/vertd:sha-9bf1ea2

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends nginx supervisor openssl; \
    rm -rf /var/lib/apt/lists/* /etc/nginx/sites-enabled/*

COPY --from=vert-build /app/build/ /srv/vert/
COPY nginx.conf /etc/nginx/conf.d/vert.conf
COPY supervisord.conf /etc/supervisor/vert.conf
COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="vert" \
      org.opencontainers.image.description="VERT file converter with its own vertd video server in one container" \
      org.opencontainers.image.licenses="AGPL-3.0 AND GPL-3.0" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80 443
HEALTHCHECK --interval=30s --timeout=10s --start-period=20s --retries=3 \
  CMD curl -fsS -o /dev/null http://127.0.0.1/vertd/api/version || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
