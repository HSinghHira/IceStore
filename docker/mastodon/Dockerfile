# syntax=docker/dockerfile:1.7
#
# Mastodon, as linuxserver.io ships it (web, streaming and Sidekiq behind
# its nginx), with PostgreSQL 17 and Redis inside the container (s6
# longruns svc-postgres and svc-redis, both on 127.0.0.1 with their data in
# /config), so it is one app with one folder. The IceStore start script
# makes every secret Mastodon needs on first start, and init-icestore-admin
# makes the owner account once and prints it in a CREDENTIALS box; then
# upstream's /init runs.
#
# Start order: init-nginx-end -> svc-postgres, svc-redis ->
# init-icestore-dbwait (makes the mastodon role and database) ->
# init-mastodon-config (upstream: db:prepare) -> init-icestore-admin ->
# init-config-end -> the Mastodon services.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lscr.io/linuxserver/mastodon:v5.0.4-ls236

RUN apk add --no-cache postgresql17 postgresql17-contrib redis openssl

COPY s6/ /etc/s6-overlay/s6-rc.d/
RUN set -eux; \
    for s in svc-postgres svc-redis init-icestore-dbwait init-icestore-admin; do \
      chmod +x "/etc/s6-overlay/s6-rc.d/$s/run"; \
      touch "/etc/s6-overlay/s6-rc.d/user/contents.d/$s"; \
    done; \
    touch /etc/s6-overlay/s6-rc.d/init-mastodon-config/dependencies.d/init-icestore-dbwait \
          /etc/s6-overlay/s6-rc.d/init-mastodon-config/dependencies.d/svc-redis \
          /etc/s6-overlay/s6-rc.d/init-config-end/dependencies.d/init-icestore-admin

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="mastodon" \
      org.opencontainers.image.description="Mastodon with PostgreSQL and Redis inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
