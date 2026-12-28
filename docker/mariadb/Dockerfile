# syntax=docker/dockerfile:1.7
#
# MariaDB, as linuxserver.io ships it, plus one IceStore start script:
# makes the root password (and one for MYSQL_USER) on first start, kept in /config/.icestore-secrets.env, and prints them in a CREDENTIALS box.
# Then upstream's /init runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lscr.io/linuxserver/mariadb:11.8.10-r0-ls245

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
# lib.sh makes secrets with openssl; add it when the base lacks it.
RUN command -v openssl >/dev/null 2>&1 || apk add --no-cache openssl
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="mariadb" \
      org.opencontainers.image.description="MariaDB with a per-install root password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
