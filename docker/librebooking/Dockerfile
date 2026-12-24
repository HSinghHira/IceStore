# syntax=docker/dockerfile:1.7
#
# LibreBooking, as upstream ships it, plus MariaDB inside and one IceStore
# start script: per-install secrets and database password, made on the first
# start and kept in /data. supervisord runs MariaDB and LibreBooking.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM librebooking/librebooking:8.0.0

USER root
RUN apt-get update && apt-get install -y --no-install-recommends mariadb-server mariadb-client supervisor openssl util-linux curl ca-certificates tzdata && rm -rf /var/lib/apt/lists/* \
 && cp /config/lb-jobs-cron /usr/local/share/lb-jobs-cron

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/librebooking-svc
COPY supervisord.conf /etc/icestore-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/librebooking-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="librebooking" \
      org.opencontainers.image.description="LibreBooking with MariaDB inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
