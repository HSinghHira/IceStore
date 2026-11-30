# syntax=docker/dockerfile:1.7
#
# SillyTavern, as upstream ships it, plus one IceStore start script that
# turns on its built-in password (basic auth) with a password made for each
# install, kept in the config folder. Upstream's default whitelist only lets
# in the same machine, and SillyTavern refuses to listen on the network with
# neither, so this is what makes it reachable from your other devices.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/sillytavern/sillytavern:1.19.1

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="sillytavern" \
      org.opencontainers.image.description="SillyTavern with a per-install password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["tini", "--", "/usr/local/bin/icestore-init"]
CMD ["./docker-entrypoint.sh"]
