# syntax=docker/dockerfile:1.7
#
# Invidious for IceStore, in one container: PostgreSQL, Invidious and
# Invidious companion (which fetches the videos from YouTube; Invidious can't
# play videos without it). Upstream runs them as three containers.
#
#   - The base is the official PostgreSQL image (Debian), so the database is
#     PostgreSQL as upstream ships it.
#   - Invidious is a static binary; it and its assets, locales and SQL files
#     are copied from upstream's image. Upstream's release tags are amd64
#     only (the arm64 build has its own "-arm64" tag), so this image is
#     amd64 only.
#   - Invidious companion publishes only rolling images, so it is compiled
#     here with Deno from one pinned commit, the way its Dockerfile does it.
#   - supervisord runs all three; icestore-init.sh makes the database
#     password, the HMAC key and the companion key on the first start.
#
# The daily bumper (update-upstream.yml) moves the image tags below. To move
# the companion, change COMPANION_REF and bump docker/invidious/VERSION.

ARG COMPANION_REF=2476628b772d7a91322fe0a903ce577ba830e289

FROM quay.io/invidious/invidious:2.20261114.0 AS img-invidious
FROM denoland/deno:2.9.10 AS img-deno

FROM img-deno AS companion-build
ARG COMPANION_REF
RUN set -eux; \
    apt-get update; apt-get install -y --no-install-recommends git ca-certificates; \
    git clone https://github.com/iv-org/invidious-companion.git /app; \
    cd /app; git checkout "$COMPANION_REF"; \
    deno task compile; \
    ./invidious_companion --help >/dev/null 2>&1 || true; \
    ls -l /app/invidious_companion

# PostgreSQL 17 (upstream's compose still names 14, which reaches its end of
# life in November 2026; Invidious works on newer majors).
# auto-update: keep-major
FROM postgres:17.12-trixie

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends supervisor librsvg2-bin fonts-open-sans ca-certificates openssl wget; \
    rm -rf /var/lib/apt/lists/*; \
    ln -sf /etc/ssl/certs/ca-certificates.crt /etc/ssl/cert.pem; \
    groupadd -g 1000 invidious; useradd -u 1000 -g invidious -M -d /invidious -s /usr/sbin/nologin invidious; \
    groupadd -g 10001 companion; useradd -u 10001 -g companion -M -d /opt/companion -s /usr/sbin/nologin companion

COPY --from=img-invidious /invidious /invidious
COPY --from=companion-build /app/invidious_companion /opt/companion/invidious_companion
COPY --from=companion-build /app/config /opt/companion/config

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="invidious" \
      org.opencontainers.image.description="Invidious with Invidious companion and PostgreSQL inside" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:3000/api/v1/stats || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
