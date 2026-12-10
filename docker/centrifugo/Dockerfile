# syntax=docker/dockerfile:1.7
#
# Centrifugo, as upstream ships it, plus one IceStore start script that
# turns on the admin web page with a password made for this install, and
# makes the HTTP API key and the HMAC key for client tokens.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM centrifugo/centrifugo:v6.10.5
USER root
RUN apk add --no-cache setpriv openssl

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="centrifugo" \
      org.opencontainers.image.description="Centrifugo with the admin page on and per-install keys" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV CENTRIFUGO_HEALTH_ENABLED=true \
    AIO_CRED_FILE=/tmp/icestore-credentials
WORKDIR /centrifugo
EXPOSE 8000
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["centrifugo"]
