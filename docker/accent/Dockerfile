# syntax=docker/dockerfile:1.7
#
# Accent, as upstream ships it, plus:
#   - PostgreSQL (Debian's apt) and supervisord, so the database upstream
#     expects next to it lives in the same container;
#   - one IceStore start script that makes the session key, the signing salt
#     and the vault key for this install (kept in /data) and wires them up.
# Upstream's docker-entrypoint.sh (migrate, seed, start) still runs the app.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM mirego/accent:v1.32.1

USER root
RUN apt-get update && apt-get install -y --no-install-recommends postgresql supervisor curl \
 && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/accent-svc
COPY supervisord.conf /etc/icestore-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/accent-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="accent" \
      org.opencontainers.image.description="Accent with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 4000
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
