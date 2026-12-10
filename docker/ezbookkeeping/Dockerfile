# syntax=docker/dockerfile:1.7
#
# ezBookkeeping, as upstream ships it, plus one IceStore start script that
# makes the signing secret_key for each install on the first start (kept in
# /ezbookkeeping/data/icestore) and gives the data folders to upstream's
# user (1000).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM mayswind/ezbookkeeping:2.2.0

USER root
# Busybox's setpriv can't change user; util-linux's can. openssl for lib.sh.
RUN apk add --no-cache setpriv openssl

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="ezbookkeeping" \
      org.opencontainers.image.description="ezBookkeeping with a per-install secret key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/docker-entrypoint.sh"]
