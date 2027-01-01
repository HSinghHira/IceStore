# syntax=docker/dockerfile:1.7
#
# NetBox, as linuxserver.io ships it, with PostgreSQL 17 and Redis inside
# the container (s6 longruns svc-postgres and svc-redis, both on 127.0.0.1
# with their data in /config), so it is one app with one folder. The
# IceStore start script makes the database password and the admin password
# on first start and prints the login in a CREDENTIALS box; then upstream's
# /init runs.
#
# Start order: init-config-end -> svc-postgres, svc-redis ->
# init-icestore-dbwait (makes the netbox role and database) ->
# init-netbox-prepare (upstream: migrations, admin user) -> svc-netbox.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lscr.io/linuxserver/netbox:v4.7.8-ls403

RUN apk add --no-cache postgresql17 postgresql17-contrib redis openssl

COPY s6/ /etc/s6-overlay/s6-rc.d/
RUN chmod +x /etc/s6-overlay/s6-rc.d/svc-postgres/run \
             /etc/s6-overlay/s6-rc.d/svc-redis/run \
             /etc/s6-overlay/s6-rc.d/init-icestore-dbwait/run \
 && touch /etc/s6-overlay/s6-rc.d/user/contents.d/svc-postgres \
          /etc/s6-overlay/s6-rc.d/user/contents.d/svc-redis \
          /etc/s6-overlay/s6-rc.d/user/contents.d/init-icestore-dbwait \
          /etc/s6-overlay/s6-rc.d/init-netbox-prepare/dependencies.d/init-icestore-dbwait \
          /etc/s6-overlay/s6-rc.d/init-netbox-prepare/dependencies.d/svc-redis

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="netbox" \
      org.opencontainers.image.description="NetBox with PostgreSQL and Redis inside and a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
