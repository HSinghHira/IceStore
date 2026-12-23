# syntax=docker/dockerfile:1.7
#
# Plumio, as upstream ships it, plus one IceStore start script that makes
# this install's JWT_SECRET and ENCRYPTION_KEY on the first start and keeps
# them in /data. Upstream's compose file expects you to make both by hand.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/albertasaftei/plumio:2.13.1

RUN apk add --no-cache openssl
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="plumio" \
      org.opencontainers.image.description="Plumio with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["sh", "/app/start.sh"]
