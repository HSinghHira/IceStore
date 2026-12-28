# syntax=docker/dockerfile:1.7
#
# traQ, the team messenger, as one container:
#   - the traQ web app image (Caddy serving the UI) as the base;
#   - the traQ server binary, copied from upstream's server image;
#   - MariaDB (Alpine's package) and supervisord, so the database upstream
#     runs as a second container lives in the same one;
#   - Caddy also sends /api and /.well-known to the server, the job
#     upstream's separate reverse proxy does;
#   - one IceStore start script that makes the database password and the
#     admin password for this install.
#
# The daily bumper (update-upstream.yml) moves the tags below.

FROM ghcr.io/traptitech/traq:3.34.1 AS img-traq
FROM ghcr.io/traptitech/traq-ui:3.35.3

USER 0:0
RUN apk add --no-cache mariadb mariadb-client supervisor setpriv openssl tzdata curl bash jq \
 && addgroup -S traq && adduser -S -D -H -G traq -s /sbin/nologin traq
COPY --from=img-traq /app/traQ /usr/local/bin/traQ

# The UI's search and calls need Elasticsearch and LiveKit, which this app
# doesn't run, so they are off (upstream's own override folder).
COPY config.js /app/override/config.js
COPY Caddyfile /etc/caddy/Caddyfile

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/traq-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/traq-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="traq" \
      org.opencontainers.image.description="traQ team messenger with MariaDB inside and per-install passwords" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
STOPSIGNAL SIGTERM

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
