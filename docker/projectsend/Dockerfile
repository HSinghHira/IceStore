# syntax=docker/dockerfile:1.7
#
# ProjectSend in one container: upstream's image (nginx, PHP-FPM, queue
# workers and the scheduler under supervisord) plus MariaDB from Alpine,
# since ProjectSend needs a MySQL-type database. The start script makes a
# per-install database password and first admin password, starts MariaDB
# with its files in /data/mysql, then runs upstream's entrypoint, which
# migrates and creates the admin from ADMIN_EMAIL and ADMIN_PASSWORD.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM projectsend/projectsend:2.10.0

RUN apk add --no-cache mariadb mariadb-client openssl bash curl \
 && rm -rf /var/lib/mysql/*

COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
COPY icestore-start.sh /usr/local/bin/icestore-start
RUN chmod +x /usr/local/bin/icestore-start /usr/local/lib/icestore/credentials.sh

ENV DB_CONNECTION=mysql \
    DB_HOST=127.0.0.1 \
    DB_PORT=3306 \
    DB_DATABASE=projectsend \
    DB_USERNAME=projectsend \
    ADMIN_EMAIL=admin@example.com

LABEL org.opencontainers.image.title="projectsend" \
      org.opencontainers.image.description="ProjectSend with MariaDB inside and per-install passwords" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
VOLUME /data
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-start"]
CMD ["supervisord","-c","/etc/supervisord.conf"]
