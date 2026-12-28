# syntax=docker/dockerfile:1.7
#
# shadPS4, as linuxserver.io ships it, plus one IceStore start script
# that makes a login for the web desktop on first start (kept in /config/.icestore-secrets.env),
# hands it to the image as PASSWORD and prints the login in a
# CREDENTIALS box. Then upstream's /init runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lscr.io/linuxserver/shadps4:shadPS4QtLauncher-2026-12-26-3bf20a1c80e8d8aa582479c2c0318ffc4abe5c91-ls62

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="shadps4" \
      org.opencontainers.image.description="shadPS4 in the browser with a per-install login" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
