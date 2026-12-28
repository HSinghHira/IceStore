# syntax=docker/dockerfile:1.7
#
# Spacedrive server, as upstream ships it, plus one IceStore start script that
# makes a per-install sign-in password on the first start. The image is
# distroless with BusyBox, so the script is plain sh.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/spacedriveapp/spacedrive/server:0.4.2

USER 0:0
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="spacedrive" \
      org.opencontainers.image.description="Spacedrive server with a per-install sign-in password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080 7373
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
