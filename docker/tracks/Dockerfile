# syntax=docker/dockerfile:1.7
#
# Tracks, as upstream ships it, plus one IceStore start script that:
#   - makes SECRET_KEY_BASE on first start and keeps it in /data;
#   - keeps the SQLite database in /data (the image already has the sqlite3
#     adapter; upstream's compose file runs MariaDB as a second container
#     with an empty root password);
#   - runs the database migrations on every start, which upstream asks you
#     to run by hand.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM tracksapp/tracks:v2.8.0

COPY icestore-start.sh /usr/local/bin/icestore-start
RUN chmod +x /usr/local/bin/icestore-start

LABEL org.opencontainers.image.title="tracks" \
      org.opencontainers.image.description="Tracks with SQLite and a per-install secret key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV RAILS_ENV=production DATABASE_TYPE=sqlite3 DATABASE_NAME=/data/tracks.sqlite3 \
    DATABASE_HOST= DATABASE_PORT= DATABASE_USERNAME= DATABASE_PASSWORD_EMPTY=1
EXPOSE 3000
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:3000/login || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-start"]
CMD ["./bin/rails", "server", "-b", "0.0.0.0"]
