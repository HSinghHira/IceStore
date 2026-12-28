# syntax=docker/dockerfile:1.7
#
# rathole, as upstream ships it, plus one IceStore start script that writes a
# server.toml with a per-install token on the first start.
# Upstream's image has no shell (distroless), so BusyBox is copied in for the
# start script.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM rapiz1/rathole:v0.5.0

USER 0:0
COPY --from=busybox:1.38.0-musl /bin/busybox /bin/busybox
RUN ["/bin/busybox", "--install", "-s", "/bin"]

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="rathole" \
      org.opencontainers.image.description="rathole server with a per-install token" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8431 8432 8433
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
