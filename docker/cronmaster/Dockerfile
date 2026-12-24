# syntax=docker/dockerfile:1.7
#
# Cronmaster, as upstream ships it (Node, Alpine), plus one IceStore start
# script that gives every install its own sign-in password (made on first
# start, kept in /app/data) and shows it in a CREDENTIALS box. Upstream asks
# for AUTH_PASSWORD in the compose file, which would be the same for
# everyone who installs from IceStore.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/fccview/cronmaster:2.5.1

# Cronmaster edits the host's crontabs, which needs root (upstream's compose
# sets user: root).
USER root

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="cronmaster" \
      org.opencontainers.image.description="Cronmaster with a per-install sign-in password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["node", "server.js"]
