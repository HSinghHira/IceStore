# syntax=docker/dockerfile:1.7
#
# OpenTripPlanner, as upstream ships it (opentripplanner/opentripplanner), plus one IceStore start script
# that waits until map data is in the data folder, builds and saves the graph
# once, then starts the server from the saved graph on every start.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM opentripplanner/opentripplanner:2.10.0

USER 0:0
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="opentripplanner" \
      org.opencontainers.image.description="OpenTripPlanner with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/docker-entrypoint.sh", "--load", "--serve"]
