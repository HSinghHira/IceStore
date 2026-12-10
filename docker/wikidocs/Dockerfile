# syntax=docker/dockerfile:1.7
#
# Wiki|Docs, as upstream ships it, plus one IceStore start script that
# replaces the image's insecure default SECRET (it signs sign-ins and hashes
# account passwords) with one made for this install.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM zavy86/wikidocs:2.0.7
USER root
RUN apk add --no-cache setpriv openssl

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="wikidocs" \
      org.opencontainers.image.description="Wiki|Docs with a per-install secret" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials
EXPOSE 3210
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["node", "/app/backend/dist/backend/src/main.js"]
