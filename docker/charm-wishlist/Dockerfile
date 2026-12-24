# syntax=docker/dockerfile:1.7
#
# Wishlist (Charm's SSH directory), as upstream ships it (distroless), plus
# a static busybox and one IceStore start script that writes a starter
# config (listening on 2222, one entry for the ZimaOS box itself) into the
# data folder on the first start and runs `wishlist serve` from there, so
# the server's host key and its own client key are kept between updates.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/charmbracelet/wishlist:v0.15.2

COPY --from=busybox:1.38.0-musl /bin/busybox /bin/busybox
RUN ["/bin/busybox", "--install", "-s", "/bin"]

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN ["/bin/busybox", "chmod", "+x", "/usr/local/bin/icestore-init"]

LABEL org.opencontainers.image.title="charm-wishlist" \
      org.opencontainers.image.description="Wishlist SSH directory with a starter config in /data" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["serve"]
