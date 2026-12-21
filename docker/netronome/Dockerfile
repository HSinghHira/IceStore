# syntax=docker/dockerfile:1.7
#
# Netronome, as upstream ships it, plus one IceStore start script that gives
# every install its own session secret (made on first start, kept in the data
# folder). Without one, upstream keeps sign-ins in memory only, so everyone
# is signed out after each restart or update.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/autobrr/netronome:v0.17.0

COPY icestore-init.sh /usr/local/bin/icestore-init

# Upstream runs as the user netronome, which can't write the root-owned data
# folder ZimaOS makes. Running as root inside the container also gives MTR and
# privileged ping the raw sockets they need.
USER root
RUN chmod +x /usr/local/bin/icestore-init

# Listen on every address, not only 127.0.0.1, so other devices can open it.
# The database (netronome.db) stays in /data, the working folder.
ENV NETRONOME__HOST=0.0.0.0 \
    NETRONOME__PORT=7575

LABEL org.opencontainers.image.title="netronome" \
      org.opencontainers.image.description="Netronome with a per-install session secret" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["serve"]
