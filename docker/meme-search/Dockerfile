# syntax=docker/dockerfile:1.7
#
# Meme Search, as upstream ships it, plus:
#   - PostgreSQL 17 with pgvector (PGDG) and supervisord, so the database
#     upstream runs as a second container lives in the same one;
#   - one IceStore start script that runs PostgreSQL with pgvector and the background jobs inside, and gives every install its own SECRET_KEY_BASE (upstream's image ships a fixed one), made on the first start and kept in /data.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/neonwatty/meme_search:v2.3.2

USER 0:0
# PostgreSQL 17 with pgvector from the PostgreSQL project's apt repository
# (PGDG); Debian bookworm has no pgvector package.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl gnupg; \
    . /etc/os-release; \
    curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc | gpg --dearmor -o /usr/share/keyrings/pgdg.gpg; \
    echo "deb [signed-by=/usr/share/keyrings/pgdg.gpg] https://apt.postgresql.org/pub/repos/apt ${VERSION_CODENAME}-pgdg main" > /etc/apt/sources.list.d/pgdg.list; \
    mkdir -p /etc/postgresql-common/createcluster.d; \
    echo "create_main_cluster = false" > /etc/postgresql-common/createcluster.d/icestore.conf; \
    apt-get update; \
    apt-get install -y --no-install-recommends postgresql-17 postgresql-17-pgvector supervisor util-linux openssl tzdata bash; \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/meme-search-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/meme-search-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="meme-search" \
      org.opencontainers.image.description="Meme Search with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 3000
STOPSIGNAL SIGTERM

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
