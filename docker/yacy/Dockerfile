# syntax=docker/dockerfile:1.7
#
# YaCy, as upstream ships it, plus one IceStore start script that replaces
# the image's known admin password (admin / yacy) with a random one for each
# install, prints it in the CREDENTIALS box, makes the data folder ZimaOS
# creates (owned by root) writable for the yacy user and then starts YaCy
# as that user, as upstream does.
#
# Upstream's Docker Hub image is only tagged latest (the newest release);
# rebuild this image to pick up a new YaCy release.

FROM yacy/yacy_search_server:latest

USER root
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="yacy" \
      org.opencontainers.image.description="YaCy with a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /opt
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/bin/sh", "/opt/yacy_search_server/startYACY.sh", "-f"]
