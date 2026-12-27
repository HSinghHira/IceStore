# syntax=docker/dockerfile:1.7
#
# NZBGet, as linuxserver.io ships it, plus one IceStore start script
# that makes a web password on first start (kept in /config/.icestore-secrets.env),
# hands it to the image as NZBGET_PASS and prints the login in a
# CREDENTIALS box. Then upstream's /init runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lscr.io/linuxserver/nzbget:v26.3-ls278

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="nzbget" \
      org.opencontainers.image.description="NZBGet with a per-install web password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
