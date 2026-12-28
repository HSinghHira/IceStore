# syntax=docker/dockerfile:1.7
#
# Pydio Cells, as linuxserver.io ships it, with MariaDB inside the container
# (s6 longrun svc-mariadb on 127.0.0.1:3306, data in /config/mysql), so it
# is one app with one folder. The IceStore start script makes the database
# password on first start and prints it in a CREDENTIALS box for the setup
# wizard; then upstream's /init runs.
#
# Start order: init-config-end -> svc-mariadb -> init-icestore-dbwait ->
# svc-pydio-cells.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lscr.io/linuxserver/pydio-cells:v5.1.2-ls224

RUN apk add --no-cache mariadb mariadb-client openssl

COPY s6/ /etc/s6-overlay/s6-rc.d/
RUN chmod +x /etc/s6-overlay/s6-rc.d/svc-mariadb/run \
             /etc/s6-overlay/s6-rc.d/init-icestore-dbwait/run \
 && touch /etc/s6-overlay/s6-rc.d/user/contents.d/svc-mariadb \
          /etc/s6-overlay/s6-rc.d/user/contents.d/init-icestore-dbwait \
          /etc/s6-overlay/s6-rc.d/svc-pydio-cells/dependencies.d/init-icestore-dbwait

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="pydio-cells" \
      org.opencontainers.image.description="Pydio Cells with MariaDB inside and a per-install database password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
