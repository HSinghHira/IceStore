# syntax=docker/dockerfile:1.7
#
# Kinto, as upstream ships it, plus PostgreSQL 15 and supervisord, so the data
# survives restarts (upstream's image keeps everything in memory) and one
# IceStore start script that writes kinto.ini on the first start with this
# install's own secrets, and creates the admin account.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM kinto/kinto-server:26.6.2

USER root
RUN apt-get update \
 && apt-get install -y --no-install-recommends postgresql-15 supervisor curl \
 && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/kinto-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/kinto-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="kinto" \
      org.opencontainers.image.description="Kinto with PostgreSQL inside, per-install secrets and an admin account" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV KINTO_INI=/data/kinto.ini PORT=8888
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1:8888/v1/__heartbeat__ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
