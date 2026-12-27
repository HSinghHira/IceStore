# syntax=docker/dockerfile:1.7
#
# Apache Jena Fuseki, as upstream ships it (secoresearch/fuseki), plus one IceStore start script
# that keeps one admin password per install (made on first start, kept in the
# databases folder) instead of a new random one on every start, and prints
# it in a CREDENTIALS box.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM secoresearch/fuseki:6.4.0

USER root

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="fuseki" \
      org.opencontainers.image.description="Apache Jena Fuseki with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/docker-entrypoint.sh", "java", "-cp", "*:/javalibs/*", "org.apache.jena.fuseki.main.cmds.FusekiServerCmd"]
