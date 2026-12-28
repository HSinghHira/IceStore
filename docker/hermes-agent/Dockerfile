# syntax=docker/dockerfile:1.7
#
# Hermes Agent, as upstream ships it (nousresearch/hermes-agent), plus one IceStore start script
# that gives every install its own dashboard password (made on first start,
# kept in /opt/data), turns the web dashboard on and prints the login in a
# CREDENTIALS box.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM nousresearch/hermes-agent:v2026.9.24

USER 0:0
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="hermes-agent" \
      org.opencontainers.image.description="Hermes Agent with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/opt/hermes/docker/entrypoint-dispatch.sh", "gateway", "run"]
