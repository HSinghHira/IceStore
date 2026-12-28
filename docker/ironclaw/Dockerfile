# syntax=docker/dockerfile:1.7
#
# IronClaw, as upstream ships it (nearaidev/ironclaw), plus one IceStore start script
# that gives every install its own web chat token (the sign-in key, at least 32
# bytes as upstream asks), made on the first start and kept in the data
# folder, and makes the web chat listen on your network.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM nearaidev/ironclaw:1.4.1

USER 0:0
# Upstream's image sets 127.0.0.1 (container-only); listen on the published port.
ENV IRONCLAW_REBORN_SERVE_HOST=0.0.0.0
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="ironclaw" \
      org.opencontainers.image.description="IronClaw with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["ironclaw-reborn-entrypoint"]
