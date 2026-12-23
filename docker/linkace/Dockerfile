# syntax=docker/dockerfile:1.7
#
# LinkAce, as upstream ships it (Caddy, PHP-FPM and SQLite in one image),
# plus one IceStore start script that makes APP_KEY on first start and
# keeps it, the SQLite database and LinkAce's uploads and logs in /data,
# then runs upstream's supervisord as www-data like upstream does.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM linkace/linkace:v2.6.5

USER root
# util-linux setpriv (BusyBox's cannot change users); openssl for the key.
RUN apk add --no-cache setpriv openssl curl
RUN cd /app/storage; \
    mv app /opt/linkace-storage-app.dist; ln -s /data/storage/app app; \
    rm -rf logs; ln -s /data/storage/logs logs
COPY icestore-start.sh /usr/local/bin/icestore-start
RUN chmod +x /usr/local/bin/icestore-start

LABEL org.opencontainers.image.title="linkace" \
      org.opencontainers.image.description="LinkAce with SQLite in /data and a per-install app key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

# The setup wizard checks the MySQL fields even for SQLite ("The db user
# format is invalid" when they are empty), so they get unused values.
ENV DB_CONNECTION=sqlite DB_DATABASE=/data/database.sqlite \
    DB_HOST=127.0.0.1 DB_PORT=3306 DB_USERNAME=linkace
EXPOSE 80
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-start"]
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor.d/supervisord.ini"]
