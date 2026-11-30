# syntax=docker/dockerfile:1.7
#
# Note Mark, as upstream ships it, plus one IceStore start script that gives
# every install its own AUTH_TOKEN__SECRET (upstream has no default and won't
# start without one), kept in /data. Upstream's image is distroless (no
# shell), so a static busybox is added for the script and the healthcheck.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/enchant97/note-mark:1.1.2

COPY --from=busybox:1.38.0-musl /bin/busybox /bin/busybox
RUN ["/bin/busybox", "--install", "-s", "/bin"]

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="note-mark" \
      org.opencontainers.image.description="Note Mark with a per-install token secret" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/note-mark", "serve"]
