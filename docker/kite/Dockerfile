# syntax=docker/dockerfile:1.7
#
# Kite all-in-one. CI runs ../_common/capture-meta.sh first (it fills ./meta).
# To bump a version, change the tag on a FROM line below and rebuild.
#
# Services inside:
#   postgres  built-in (PostgreSQL 18 from the PGDG apt repo, data in /data/postgres)
#   silo      built-in (the Silo binary from pgsty/silo: S3 storage for uploaded
#             assets and database backups, in place of upstream's MinIO container)
#   kite      chroot   (merlintor/kite: the API, the Discord bots and the web app
#             in one Go binary, run in its own Debian image with ffmpeg)
#   gateway   built-in (nginx on 8080)

FROM merlintor/kite:v0.14.0 AS img-kite
FROM pgsty/silo:RELEASE.2027-01-01T00-00-00Z AS img-silo

# Silo ships one static binary; it runs as a built-in service.
FROM debian:bookworm-slim AS silo-bin
COPY --from=img-silo / /silo-root
RUN set -eu; \
    bin=$(find /silo-root -maxdepth 5 -type f -perm /111 -name minio | head -n1); \
    [ -n "$bin" ] || bin=$(find /silo-root -maxdepth 5 -type f -perm /111 -name 'silo*' | head -n1); \
    [ -n "$bin" ] || { echo "could not find the silo/minio binary in the silo image"; find /silo-root -maxdepth 3 -type f -perm /111 | head -50; exit 1; }; \
    echo "using $bin"; \
    install -D "$bin" /out/silo

FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    mkdir -p /etc/postgresql-common; echo 'create_main_cluster = false' > /etc/postgresql-common/createcluster.conf; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl gnupg; \
    install -d /usr/share/keyrings; \
    curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc | gpg --dearmor -o /usr/share/keyrings/pgdg.gpg; \
    echo "deb [signed-by=/usr/share/keyrings/pgdg.gpg] https://apt.postgresql.org/pub/repos/apt trixie-pgdg main" > /etc/apt/sources.list.d/pgdg.list; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        postgresql-18 nginx supervisor jq util-linux procps openssl tzdata; \
    rm -rf /var/lib/apt/lists/*

COPY --from=silo-bin /out/silo /usr/local/bin/silo

# Chroot service: Kite's whole image (Debian with ffmpeg for the audio blocks).
COPY --from=img-kite / /opt/rootfs/kite/

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY kite.toml /usr/local/share/kite/kite.toml
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="kite" \
      org.opencontainers.image.description="Kite no-code Discord bot maker in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
