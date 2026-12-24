# syntax=docker/dockerfile:1.7
#
# Keeper.sh standalone (web, API, workers, PostgreSQL, Redis and Caddy in
# one image), plus one IceStore start script that makes this install's
# secret keys on the first start, keeps them in /icestore, and sets the
# sign-in address and trusted origin from PUBLIC_URL.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/ridafkih/keeper-standalone:2.34.18

USER root
RUN apt-get update && apt-get install -y --no-install-recommends util-linux openssl curl ca-certificates tzdata && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="keeper-sh" \
      org.opencontainers.image.description="Keeper.sh with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
