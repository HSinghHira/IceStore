# syntax=docker/dockerfile:1.7
#
# Wealthfolio, as upstream ships it, plus one IceStore start script that gives
# every install its own WF_SECRET_KEY and sign-in password (stored as the
# Argon2id hash Wealthfolio wants), kept in /data. Upstream refuses to listen
# on the network without both. It starts as root to give the data folder
# ZimaOS makes to upstream's user (1000), then drops to it.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM wealthfolio/wealthfolio:3.13.1

USER root
RUN apk add --no-cache argon2 su-exec

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="wealthfolio" \
      org.opencontainers.image.description="Wealthfolio with a per-install secret key and password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/local/bin/wealthfolio-server"]
