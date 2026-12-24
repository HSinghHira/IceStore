# syntax=docker/dockerfile:1.7
#
# Chatwoot for IceStore: upstream's image (Rails on Alpine) plus PostgreSQL
# 18 with pgvector and Redis from Alpine's packages, and one supervisord that
# runs what upstream splits into four containers: postgres, redis, the Rails
# web app and the Sidekiq worker.
# The start script (runs as root) makes SECRET_KEY_BASE and the database
# password on the first start (kept in /data) and prepares/migrates the
# database on every start. The first visit opens Chatwoot's own setup page,
# where you make the admin account.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM chatwoot/chatwoot:v4.21.0

USER root
RUN apk add --no-cache postgresql18 postgresql18-contrib postgresql18-client \
      postgresql-pgvector redis supervisor openssl curl tzdata setpriv \
 && test -x /usr/libexec/postgresql18/initdb \
 && test -x /usr/libexec/postgresql18/postgres \
 && rm -rf /app/storage \
 && ln -s /data/storage /app/storage

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY icestore-supervisord.conf /etc/icestore-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="chatwoot" \
      org.opencontainers.image.description="Chatwoot with PostgreSQL, Redis and Sidekiq in one container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV NODE_ENV=production \
    RAILS_ENV=production \
    INSTALLATION_ENV=docker \
    RAILS_LOG_TO_STDOUT=true

EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1:3000/api || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
