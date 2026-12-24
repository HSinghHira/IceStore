# syntax=docker/dockerfile:1.7
#
# Sharry, as upstream ships it, plus one IceStore start script that writes
# Sharry's config file on every start: the built-in H2 database and the
# files in /data, an admin account and an invite password made for this
# install, and the address from PUBLIC_URL.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM eikek0/sharry:v1.17.0

USER root
RUN apk add --no-cache bash setpriv openssl curl ca-certificates tzdata

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="sharry" \
      org.opencontainers.image.description="Sharry with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
