# syntax=docker/dockerfile:1.7
#
# Automatisch, as upstream ships it, plus:
#   - PostgreSQL 17 and Redis (Alpine's packages; upstream's compose file
#     runs postgres and redis as two more containers) and supervisord,
#     which also runs the worker upstream runs as a fourth container;
#   - the first admin: upstream seeds user@automatisch.io / sample. Its
#     seed script now takes the email and password from ADMIN_EMAIL and
#     ADMIN_PASSWORD, which the start script makes per install;
#   - one IceStore start script that makes the encryption, webhook and app
#     secrets, the database password and the admin password on first
#     start, keeps them in /data and prints the login in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM automatischio/automatisch:0.15.0

RUN apk add --no-cache postgresql17 postgresql17-contrib postgresql17-client redis \
      supervisor setpriv openssl tzdata bash sed curl
RUN f=/automatisch/packages/backend/bin/database/seed-user.js; \
    grep -q '^createUser();$' "$f" && \
    sed -i 's/^createUser();$/createUser(process.env.ADMIN_EMAIL, process.env.ADMIN_PASSWORD);/' "$f"

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/automatisch-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/automatisch-svc /usr/local/lib/icestore/credentials.sh; \
    rm -rf /automatisch/storage; ln -s /data/storage /automatisch/storage

LABEL org.opencontainers.image.title="automatisch" \
      org.opencontainers.image.description="Automatisch with PostgreSQL, Redis and the worker inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV APP_ENV=production PORT=3000 POSTGRES_HOST=127.0.0.1 POSTGRES_PORT=5432 \
    POSTGRES_DATABASE=automatisch POSTGRES_USERNAME=automatisch \
    REDIS_HOST=127.0.0.1 REDIS_PORT=6379
EXPOSE 3000
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:3000/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
