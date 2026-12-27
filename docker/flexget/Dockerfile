# syntax=docker/dockerfile:1.7
#
# FlexGet, as linuxserver.io ships it, plus one IceStore start script
# that makes a web UI password on first start (kept in /config/.icestore-secrets.env),
# hands it to the image as FG_WEBUI_PASSWORD and prints the login in a
# CREDENTIALS box. Then upstream's /init runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lscr.io/linuxserver/flexget:v3.22.25-ls411

RUN apk add --no-cache openssl
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="flexget" \
      org.opencontainers.image.description="FlexGet with a per-install web UI password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
