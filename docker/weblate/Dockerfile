# syntax=docker/dockerfile:1.7
#
# Weblate, as upstream ships it, plus:
#   - PostgreSQL, Redis and supervisord, so the database and the cache upstream
#     runs as other containers live in the same one;
#   - one IceStore start script that makes the database password and the
#     admin password for this install (kept in /icestore).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM weblate/weblate:2026.12

USER root
# Upstream's pgdg list is for noble; its server packages need libicu74, which
# this Ubuntu release lacks, so the server comes from Ubuntu's own archive.
# supervisord comes from Weblate's own Python environment.
# PostgreSQL and Redis need to reach /run, which upstream keeps at 770.
RUN rm -f /etc/apt/sources.list.d/pgdg.list \
 && apt-get update && apt-get install -y --no-install-recommends util-linux openssl ca-certificates tzdata postgresql-18 postgresql-common postgresql-client-common/resolute postgresql-client-18 redis-server redis-tools --allow-downgrades \
 && rm -rf /var/lib/apt/lists/* \
 && chmod o+x /run \
 && ln -sf /app/venv/bin/supervisord /usr/bin/supervisord && ln -sf /app/venv/bin/supervisorctl /usr/bin/supervisorctl

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/weblate-svc
COPY supervisord.conf /etc/icestore-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/weblate-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="weblate" \
      org.opencontainers.image.description="Weblate with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
