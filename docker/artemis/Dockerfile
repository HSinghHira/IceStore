# syntax=docker/dockerfile:1.7
#
# ActiveMQ Artemis, as upstream ships it (apache/activemq-artemis), plus one IceStore start script
# that gives every install its own broker password instead of upstream's
# artemis/artemis (made on first start, kept in the instance folder) and
# prints it in a CREDENTIALS box.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM apache/activemq-artemis:2.44.0

USER root

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="artemis" \
      org.opencontainers.image.description="ActiveMQ Artemis with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/docker-run.sh", "run"]
