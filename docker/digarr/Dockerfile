# syntax=docker/dockerfile:1.7
#
# Digarr, as upstream ships it, plus one IceStore start script that
# makes this install's own secrets on first start (docker/digarr/icestore-init.sh).
# The daily bumper (update-upstream.yml) moves the tag below.

FROM iuliandita/digarr:2.8.2

USER 0:0
# --chmod, not a RUN chmod: the upstream image may run as a non-root user.
COPY --chmod=755 icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common --chmod=755 lib.sh credentials.sh /usr/local/lib/icestore/

LABEL org.opencontainers.image.title="digarr" \
      org.opencontainers.image.description="Digarr with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["bun", "dist/server/index.js"]
