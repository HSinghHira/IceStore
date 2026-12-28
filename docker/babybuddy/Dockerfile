# syntax=docker/dockerfile:1.7
#
# Baby Buddy, as linuxserver.io ships it, plus one IceStore start script:
# makes the admin password on first start (kept in /config/.icestore-secrets.env) and sets it in place of upstream's admin / admin, then prints it in a CREDENTIALS box.
# Then upstream's /init runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lscr.io/linuxserver/babybuddy:v2.11.0-ls266

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
COPY --chmod=755 icestore-admin.sh /custom-cont-init.d/90-icestore-admin
# lib.sh makes secrets with openssl; add it when the base lacks it.
RUN command -v openssl >/dev/null 2>&1 || apk add --no-cache openssl
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="babybuddy" \
      org.opencontainers.image.description="Baby Buddy with a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
