# syntax=docker/dockerfile:1.7
#
# Colanode server as upstream ships it, plus:
#   - the Colanode web app (copied from upstream's web image) served by nginx;
#   - PostgreSQL 18 with pgvector and Valkey (Alpine's packages) and
#     supervisord, so the database and Redis upstream runs as separate
#     containers live in the same one;
#   - one IceStore start script that writes the server's config.json from
#     your settings, with files stored in /data/storage.
#
# The daily bumper (update-upstream.yml) moves the tags below.

FROM ghcr.io/colanode/web:0.4.7 AS img-web
FROM ghcr.io/colanode/server:0.4.7

USER 0:0
RUN apk add --no-cache postgresql18 postgresql18-contrib postgresql18-client postgresql-pgvector \
      valkey nginx supervisor setpriv openssl tzdata curl bash jq
COPY --from=img-web /usr/share/nginx/html /usr/share/colanode-web
COPY nginx.conf /etc/nginx/http.d/default.conf

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/colanode-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/colanode-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="colanode" \
      org.opencontainers.image.description="Colanode server and web app with PostgreSQL and Valkey inside" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80 3000
STOPSIGNAL SIGTERM

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
