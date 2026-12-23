# syntax=docker/dockerfile:1.7
#
# ShipShipShip, as upstream ships it, plus one IceStore start script that
# makes this install's admin password and JWT secret on the first start and
# keeps them in /app/data. Upstream falls back to admin/admin and a fixed
# JWT key when they are not set. The image is on Debian 11, whose
# packages have left the mirrors, so nothing is installed: secrets come from
# /dev/urandom and the banner waits with the image's own wget.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM nelkinsky/shipshipship:v1.3.5

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="shipshipship" \
      org.opencontainers.image.description="ShipShipShip with a per-install admin password and JWT secret" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["./main"]
