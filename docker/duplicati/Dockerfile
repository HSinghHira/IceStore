# syntax=docker/dockerfile:1.7
#
# Duplicati, as linuxserver.io ships it, plus one IceStore start script
# that makes a web password and a settings encryption key on first start (kept in /config/.icestore-secrets.env),
# hands them to the image as DUPLICATI__WEBSERVICE_PASSWORD and SETTINGS_ENCRYPTION_KEY and prints the login in a
# CREDENTIALS box. Then upstream's /init runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lscr.io/linuxserver/duplicati:v2.4.1.2_stable_2026-11-30-ls325

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="duplicati" \
      org.opencontainers.image.description="Duplicati with a per-install web password and settings encryption key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
