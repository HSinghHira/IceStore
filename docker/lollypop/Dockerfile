# syntax=docker/dockerfile:1.7
#
# Lollypop, as linuxserver.io ships it, plus one IceStore start script
# that makes a login for the web desktop on first start (kept in /config/.icestore-secrets.env),
# hands it to the image as PASSWORD and prints the login in a
# CREDENTIALS box. Then upstream's /init runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lscr.io/linuxserver/lollypop:1.4.49-r0-ls95

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="lollypop" \
      org.opencontainers.image.description="Lollypop in the browser with a per-install login" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
