# syntax=docker/dockerfile:1.7
#
# Synapse, as upstream ships it, plus one IceStore start script that:
#   - runs upstream's own `generate` on the first start (homeserver.yaml with
#     this install's registration secret, macaroon key and signing key, and
#     SQLite), once SYNAPSE_SERVER_NAME is set;
#   - makes an admin account with a password made for this install, once
#     Synapse answers (kept in /data/icestore).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM matrixdotorg/synapse:v1.167.0

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="synapse" \
      org.opencontainers.image.description="Synapse Matrix homeserver, configured on first start with a per-install admin account" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8008
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/start.py"]
