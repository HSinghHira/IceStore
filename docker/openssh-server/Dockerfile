# syntax=docker/dockerfile:1.7
#
# OpenSSH Server, as linuxserver.io ships it, plus one IceStore start script:
# makes a password for the SSH user on first start (kept in /config/.icestore-secrets.env), turns on password sign-in until you add a key, and prints the login in a CREDENTIALS box.
# Then upstream's /init runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lscr.io/linuxserver/openssh-server:10.6_p2-r0-ls251

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
# lib.sh makes secrets with openssl; add it when the base lacks it.
RUN command -v openssl >/dev/null 2>&1 || apk add --no-cache openssl
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="openssh-server" \
      org.opencontainers.image.description="OpenSSH Server with a per-install login" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
