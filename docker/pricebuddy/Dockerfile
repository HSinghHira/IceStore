# syntax=docker/dockerfile:1.7
#
# PriceBuddy in one container: upstream's image (Laravel on Apache, with its
# cron and queue worker under supervisord) plus MariaDB from Debian, since
# PriceBuddy needs MySQL or MariaDB. The start script makes a per-install
# app key, database password and admin password, starts MariaDB with its
# files in /data/mysql, then runs upstream's /start-app.sh.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM jez500/pricebuddy:v1.1.7

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends mariadb-server \
 && rm -rf /var/lib/apt/lists/* /var/lib/mysql/*

COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
COPY icestore-start.sh /usr/local/bin/icestore-start

# storage moves into /data. upstream's start script prints every
# environment variable (passwords too), so that line goes.
RUN chmod +x /usr/local/bin/icestore-start /usr/local/lib/icestore/credentials.sh \
 && mv /app/storage /opt/pricebuddy-storage.dist \
 && ln -s /data/storage /app/storage \
 && grep -q '^printenv$' /start-app.sh \
 && sed -i 's|^printenv$|: # printenv removed by IceStore|' /start-app.sh

ENV DB_CONNECTION=mysql \
    DB_HOST=127.0.0.1 \
    DB_PORT=3306 \
    DB_DATABASE=pricebuddy \
    DB_USERNAME=pricebuddy \
    APP_USER_EMAIL=admin@example.com \
    SCRAPER_BASE_URL=http://127.0.0.1:3000

LABEL org.opencontainers.image.title="pricebuddy" \
      org.opencontainers.image.description="PriceBuddy with MariaDB inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
VOLUME /data
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-start"]
CMD ["/start-app.sh"]
