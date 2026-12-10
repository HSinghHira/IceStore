# syntax=docker/dockerfile:1.7
#
# Databag, as upstream ships it, plus one IceStore start script. Upstream
# sets the admin password from ADMIN; here it is made for each install when
# ADMIN is blank, kept in the data folder and printed in the CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM balzack/databag:0.1.18

RUN apk add --no-cache openssl
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="databag" \
      org.opencontainers.image.description="Databag with a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials
EXPOSE 7000
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/bin/sh", "-c", "/app/databag/net/server/entrypoint.sh"]
