# syntax=docker/dockerfile:1.7
#
# Offen Fair Web Analytics, as upstream ships it, plus one IceStore start
# script. Without OFFEN_SECRET upstream makes a new sign-in key on every
# start, so everyone is signed out after a restart; here the key is made
# once per install and kept in the data folder.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM offen/offen:v1.4.2

USER root
RUN apk add --no-cache su-exec openssl
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="offen" \
      org.opencontainers.image.description="Offen Fair Web Analytics with a per-install secret" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials \
    OFFEN_SERVER_PORT=8080 \
    OFFEN_DATABASE_CONNECTIONSTRING=/var/opt/offen/offen.db
EXPOSE 8080
HEALTHCHECK --interval=1m --timeout=5s CMD wget -qO- http://127.0.0.1:8080/healthz || exit 1
ENTRYPOINT ["/sbin/tini", "--", "/usr/local/bin/icestore-init"]
CMD ["offen"]
