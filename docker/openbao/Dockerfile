# syntax=docker/dockerfile:1.7
#
# OpenBao, as upstream ships it, plus one IceStore start script that runs a
# real (non-dev) server with integrated storage in /openbao/data, initialises it on
# first start, keeps the unseal key and root token in the data folder, unseals
# it on every start and prints the root token in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM openbao/openbao:2.7.4

# The start script runs as root and fixes the data folder owner; upstream's
# entrypoint then drops to the openbao user.
USER root
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

# For `docker exec openbao bao ...` and the healthcheck.
ENV BAO_ADDR=http://127.0.0.1:8200

LABEL org.opencontainers.image.title="openbao" \
      org.opencontainers.image.description="OpenBao server with integrated storage, set up and unsealed on start" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
