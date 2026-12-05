# syntax=docker/dockerfile:1.7
#
# Chhoto URL, as upstream ships it (the -alpine flavour, which has a shell),
# plus one IceStore start script that gives every install its own admin
# password, API key and session key. Upstream's compose ships a fixed
# password ("TopSecretPass"); with none at all the site is open to anyone.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM sintan1729/chhoto-url:7.11.12-alpine

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

ENV CHHOTO_DB_URL=/data/urls.sqlite \
    CHHOTO_SQLITE_USE_WAL_MODE=True \
    CHHOTO_EXIT_ON_NO_AUTH=True

LABEL org.opencontainers.image.title="chhoto-url" \
      org.opencontainers.image.description="Chhoto URL with a per-install admin password and API key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/app/chhoto-url"]
