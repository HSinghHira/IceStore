# syntax=docker/dockerfile:1.7
#
# Etherpad, as upstream ships it, plus one IceStore start script that makes
# this install's admin password, SSO client secrets and cookie key (upstream's
# settings.json.docker has fixed admin/user client secrets), and points the
# built-in sign-in (SSO) at PUBLIC_URL instead of localhost.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM etherpad/etherpad:3.3.26

USER root
# Busybox's setpriv can't change user; util-linux's can. openssl for lib.sh.
RUN apk add --no-cache setpriv openssl

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="etherpad" \
      org.opencontainers.image.description="Etherpad with per-install admin password and SSO secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials
EXPOSE 9001
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["docker-entrypoint.sh", "sh", "-c", "cd src && exec node --require tsx/cjs node/server.ts"]
