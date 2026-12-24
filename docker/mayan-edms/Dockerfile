# syntax=docker/dockerfile:1.7
#
# Mayan EDMS, as upstream ships it, plus:
#   - PostgreSQL, Redis and supervisord, so the database, the task queue and
#     the lock manager upstream runs as other containers live in the same one
#     (Redis takes RabbitMQ's place as the Celery broker);
#   - one IceStore start script that makes the database password for this
#     install (kept in /data) and points Mayan at them.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM mayanedms/mayanedms:v4.12.2

USER root
RUN apt-get update && apt-get install -y --no-install-recommends util-linux openssl curl ca-certificates tzdata supervisor postgresql postgresql-contrib redis-server && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/mayan-edms-svc
COPY supervisord.conf /etc/icestore-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/mayan-edms-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="mayan-edms" \
      org.opencontainers.image.description="Mayan EDMS with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
