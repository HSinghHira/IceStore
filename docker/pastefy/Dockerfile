# syntax=docker/dockerfile:1.7
#
# Pastefy in one container: upstream's image (Java backend that also serves
# the web app) plus MariaDB from Ubuntu, since Pastefy only works on MySQL or
# MariaDB (its SQLite driver fails on the first migration). The start script
# makes a per-install database password, starts MariaDB with its files in
# /data/mysql, then runs Pastefy in the foreground.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM interaapps/pastefy:7.2.7

USER root
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      mariadb-server openssl curl \
 && rm -rf /var/lib/apt/lists/* /var/lib/mysql/*
COPY icestore-start.sh /usr/local/bin/icestore-start
RUN chmod +x /usr/local/bin/icestore-start

ENV HTTP_SERVER_PORT=80 \
    DATABASE_DRIVER=mysql \
    DATABASE_NAME=pastefy \
    DATABASE_USER=pastefy \
    DATABASE_HOST=127.0.0.1 \
    DATABASE_PORT=3306

LABEL org.opencontainers.image.title="pastefy" \
      org.opencontainers.image.description="Pastefy with MariaDB inside and a per-install database password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
VOLUME /data
HEALTHCHECK --interval=30s --timeout=10s --start-period=90s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-start"]
CMD ["java","-jar","/usr/local/lib/backend.jar","start"]
