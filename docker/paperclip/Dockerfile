# syntax=docker/dockerfile:1.7
#
# Paperclip, as upstream ships it (its embedded PostgreSQL included), plus
# one IceStore start script that makes this install's BETTER_AUTH_SECRET and
# tool-action signing secret on first start and keeps them in /paperclip.
# Upstream's compose file asks people to make both by hand.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/paperclipai/paperclip:2026.1221.0

USER root
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="paperclip" \
      org.opencontainers.image.description="Paperclip with per-install auth secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

# Upstream's own entrypoint chain: tini, then its docker-entrypoint.sh
# (which our script execs), then node.
ENTRYPOINT ["/usr/bin/tini", "-s", "--", "/usr/local/bin/icestore-init"]
CMD ["node", "server/dist-runtime/index.mjs"]
