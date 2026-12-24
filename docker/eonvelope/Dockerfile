# syntax=docker/dockerfile:1.7
#
# Eonvelope, as upstream ships it (s6-overlay, with RabbitMQ inside), plus:
#   - MariaDB (Alpine's package) as one more s6 service on 127.0.0.1, so the
#     database upstream runs as a second container lives in the same one;
#   - a wait step so Eonvelope's migrations only run once MariaDB is up;
#   - one IceStore start script that makes this install's SECRET_KEY,
#     database password and admin password on the first start (kept in
#     /data) and shows the sign-in in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM dacid99/eonvelope:0.8.1

RUN apk add --no-cache bash curl mariadb mariadb-client openssl

# s6 services (see each run script):
#   svc-mariadb          -> after base
#   init-icestore-dbwait -> waits for MariaDB; upstream's migrations wait for it
COPY s6/ /etc/s6-overlay/s6-rc.d/
RUN chmod +x /etc/s6-overlay/s6-rc.d/svc-mariadb/run /etc/s6-overlay/s6-rc.d/init-icestore-dbwait/run \
 && touch /etc/s6-overlay/s6-rc.d/user/contents.d/svc-mariadb \
          /etc/s6-overlay/s6-rc.d/user/contents.d/init-icestore-dbwait \
          /etc/s6-overlay/s6-rc.d/migrations/dependencies.d/init-icestore-dbwait

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="eonvelope" \
      org.opencontainers.image.description="Eonvelope with MariaDB inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

# The script ends with `exec /init`, so s6-overlay still runs as PID 1.
ENTRYPOINT ["/usr/local/bin/icestore-init"]
