# syntax=docker/dockerfile:1.7
#
# TidyQuest, as upstream ships it, plus one IceStore start script that
# makes this install's own secrets on first start (docker/tidyquest/icestore-init.sh).
# The daily bumper (update-upstream.yml) moves the tag below.

FROM tidyquest/tidyquest:0.21.0

# --chmod, not a RUN chmod: the upstream image may run as a non-root user.
COPY --chmod=755 icestore-init.sh /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="tidyquest" \
      org.opencontainers.image.description="TidyQuest with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["node", "server/dist/index.js"]
