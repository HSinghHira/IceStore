# syntax=docker/dockerfile:1.7
#
# Tugtainer, as upstream ships it, plus one IceStore start script that gives
# every install its own AGENT_SECRET (required by upstream) and JWT_SECRET_KEY
# (so sign-ins survive a restart), made on first start and kept in the data
# folder.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/quenary/tugtainer:2.1.2

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="tugtainer" \
      org.opencontainers.image.description="Tugtainer container updater with a per-install agent secret and sign-in key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/app/entrypoint.sh"]
