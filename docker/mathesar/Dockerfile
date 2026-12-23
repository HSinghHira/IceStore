# syntax=docker/dockerfile:1.7
#
# Mathesar, as upstream ships it, with its database inside:
#   - upstream's image already carries PostgreSQL 17 for its "inbuilt
#     database" mode, but that mode sets a fixed password ('mathesar') and
#     keeps the cluster settings outside the data folder. This wrapper runs
#     the same PostgreSQL itself, under supervisord, with a password made for
#     each install, and keeps everything in /data;
#   - Mathesar's secret key (.secrets) and uploads (.media) are pointed into
#     /data too, so one folder holds the whole install.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM mathesar/mathesar:0.12.0

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends supervisor openssl util-linux procps curl; \
    rm -rf /var/lib/apt/lists/*; \
    rm -rf /code/.secrets /code/.media; \
    ln -s /data/secrets /code/.secrets; \
    ln -s /data/media /code/.media

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/mathesar-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/mathesar-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="mathesar" \
      org.opencontainers.image.description="Mathesar with PostgreSQL inside and a per-install database password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV PGDATA=/data/postgres POSTGRES_HOST=127.0.0.1 POSTGRES_PORT=5432 \
    POSTGRES_USER=mathesar POSTGRES_DB=mathesar_django \
    DJANGO_SETTINGS_MODULE=config.settings.production
EXPOSE 8000
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS http://127.0.0.1:8000/healthz/ready/ >/dev/null || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
