# syntax=docker/dockerfile:1.7
#
# Websurfx, as upstream ships it (ghcr.io/neon-mmd/websurfx), plus one IceStore start script
# that writes the upstream config.lua (listening on all addresses), allowlist
# and blocklist into the config folder on first start and runs Websurfx
# with them.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/neon-mmd/websurfx:v1.31.1-memory

USER 0:0
# The upstream image is FROM scratch, so a static busybox is added for the
# start script.
COPY --from=busybox:1.38.0-musl /bin/busybox /bin/busybox
RUN ["/bin/busybox", "--install", "-s", "/bin"]
COPY defaults/ /usr/local/share/icestore/
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="websurfx" \
      org.opencontainers.image.description="Websurfx with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["websurfx"]
