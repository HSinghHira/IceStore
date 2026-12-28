# syntax=docker/dockerfile:1.7
#
# bloglite, as upstream ships it (zot.huijzer.xyz/bloglite), plus one IceStore start script
# that gives every install its own admin password (made on first start, kept in
# /data) and prints the login in a CREDENTIALS box.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM zot.huijzer.xyz/bloglite:3.1.0

USER 0:0
# The upstream image has no shell, so a static busybox is added for the
# start script.
COPY --from=busybox:1.38.0-musl /bin/busybox /bin/busybox
RUN ["/bin/busybox", "--install", "-s", "/bin"]
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="bloglite" \
      org.opencontainers.image.description="bloglite with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/bloglite", "serve"]
