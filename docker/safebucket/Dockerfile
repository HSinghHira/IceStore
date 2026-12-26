# syntax=docker/dockerfile:1.7
#
# Safebucket all-in-one. CI runs ../_common/capture-meta.sh first (it fills ./meta).
# To bump a version, change the tag on a FROM line below and rebuild.
#
# Services inside:
#   silo      built-in (the Silo binary from pgsty/silo: S3 storage for the files,
#             in place of upstream's RustFS container)
#   app       native   (Safebucket: API and web app, SQLite in /data/app)
#   gateway   built-in (nginx on 8080: the app, plus the bucket path for the
#             browser's signed uploads and downloads)

FROM ghcr.io/safebucket/safebucket:0.9.3 AS img-app
FROM pgsty/silo:RELEASE.2026-12-26T00-00-00Z AS img-silo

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
    apt-get update; \
    apt-get install -y --no-install-recommends \
        ca-certificates curl nginx supervisor jq util-linux procps openssl tzdata; \
    rm -rf /var/lib/apt/lists/*

COPY --from=silo-bin /out/silo /usr/local/bin/silo

# Native service: Safebucket is one Go binary (glibc, built on Debian
# bookworm) with the web app inside.
COPY --from=img-app /app/safebucket /app/safebucket

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="safebucket" \
      org.opencontainers.image.description="Safebucket file sharing in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
