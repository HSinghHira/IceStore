# syntax=docker/dockerfile:1.7
#
# Tyk Gateway, as upstream ships it (tykio/tyk-gateway), plus one IceStore start script
# that gives every install its own gateway secret (the key for the /tyk
# management API), made on the first start and kept in the data folder,
# and keeps API and policy definitions in the data folder.
# Then upstream's own start runs, unchanged. The image has no shell, so
# BusyBox is added for the script.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM tykio/tyk-gateway:v5.17.0

USER 0:0
# The image is distroless (no shell); BusyBox gives the start script one.
COPY --from=busybox:1.38.0-musl /bin/busybox /bin/busybox
RUN ["/bin/busybox", "--install", "-s", "/bin"]
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="tyk" \
      org.opencontainers.image.description="Tyk Gateway with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/opt/tyk-gateway/tyk", "--conf=/opt/tyk-gateway/tyk.conf"]
