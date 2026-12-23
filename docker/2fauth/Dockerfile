# syntax=docker/dockerfile:1.7
#
# 2FAuth, as upstream ships it, plus one IceStore start script that makes
# the Laravel APP_KEY for each install on the first start (kept in
# /2fauth/icestore) and gives the data folder to upstream's user (1000).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM 2fauth/2fauth:10.0.0

USER root
# Busybox's setpriv can't change user; util-linux's can.
RUN apk add --no-cache setpriv

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="2fauth" \
      org.opencontainers.image.description="2FAuth with a per-install Laravel APP_KEY" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials
EXPOSE 8000
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/local/bin/entrypoint.sh"]
