# syntax=docker/dockerfile:1.7
#
# FUTO Notes Server, as upstream ships it, plus one IceStore start script that
# makes this install's own secrets on first start (docker/futo-notes/icestore-init.sh).
# The daily bumper (update-upstream.yml) moves the tag below.

FROM futotech/notes-server:v0.8.1

# --chmod, not a RUN chmod: the upstream image may run as a non-root user.
COPY --chmod=755 icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common --chmod=755 lib.sh credentials.sh /usr/local/lib/icestore/

LABEL org.opencontainers.image.title="futo-notes" \
      org.opencontainers.image.description="FUTO Notes Server with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["futo-notes-server"]
