# syntax=docker/dockerfile:1.7
#
# QloApps for IceStore: upstream's official image (Ubuntu, Apache, PHP 8.4
# and MySQL 8 in one container) with an IceStore start script.
#
# Upstream's image keeps the shop files inside the container, starts an SSH
# server and opens MySQL to the network with one root password. This image
# instead:
#   - moves the shop files to /data/www (copied there on the first start), so
#     the settings, uploads and modules survive updates;
#   - keeps MySQL's data in /data/mysql, listening on 127.0.0.1 only, with a
#     database user and password made for this install;
#   - does not start SSH;
#   - after the web installer has run, removes the install folder and gives
#     the admin folder a secret name on the next start (QloApps blocks the
#     back office until both are done), and shows its address in the log.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM webkul/qloapps_docker:1.8.0

RUN set -eux; \
    mv /home/qloapps/www/QloApps /opt/qloapps-dist; \
    ln -s /data/www /home/qloapps/www/QloApps; \
    printf '[mysqld]\ndatadir = /data/mysql\nbind-address = 127.0.0.1\nmysqlx = OFF\nsql_mode = ""\n' \
      > /etc/mysql/mysql.conf.d/zz-icestore.cnf; \
    rm -f /etc/mysql/mysql.conf.d/qloapps.cnf; \
    ln -sf /dev/stderr /var/log/apache2/error.log; \
    ln -sf /dev/stdout /var/log/apache2/access.log

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="qloapps" \
      org.opencontainers.image.description="QloApps with MySQL inside, files and database in /data" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
