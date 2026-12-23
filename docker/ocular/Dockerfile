# syntax=docker/dockerfile:1.7
#
# Ocular, as upstream ships it, plus one IceStore start script that gives
# every install its own GENESIS_JWT_SECRET and first admin password (made on
# first start, kept in the data folder), and fills in upstream's required
# settings so Ocular works over plain http on a home network.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/simonwep/ocular:v2.5.0

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="ocular" \
      org.opencontainers.image.description="Ocular budget planner with a per-install JWT secret and admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/entrypoint.sh"]
