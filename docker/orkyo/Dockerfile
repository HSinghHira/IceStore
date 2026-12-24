# syntax=docker/dockerfile:1.7
#
# Orkyo Community all-in-one: everything upstream's release/compose.yml runs
# as eight containers, in one image:
#   postgres   PostgreSQL 16 (PGDG), databases orkyo_community and keycloak
#   redis      Redis (upstream uses Valkey 8; same protocol) for BFF sessions
#   keycloak   upstream's Keycloak image (realm baked in), chroot, port 8180
#   kcconfig   upstream's keycloak-converge.py, one-shot, on every start
#   migrator   upstream's migrator image, one-shot, chroot
#   api        ASP.NET API, chroot, port 5000
#   worker     background jobs, chroot
#   gateway    nginx on 8080: the frontend's static files, /api -> api,
#              /auth/ -> keycloak (the frontend image's own nginx layout)
# CI runs ../_common/capture-meta.sh first (it fills ./meta).
#   docker buildx build --build-context common=docker/_common docker/orkyo
# Upstream publishes amd64 images only.

FROM ghcr.io/kymr10n/orkyo-community-api:2.4.1 AS img-api
FROM ghcr.io/kymr10n/orkyo-community-worker:2.4.1 AS img-worker
FROM ghcr.io/kymr10n/orkyo-community-migrator:2.4.1 AS img-migrator
FROM ghcr.io/kymr10n/orkyo-community-keycloak:2.4.1 AS img-keycloak
FROM ghcr.io/kymr10n/orkyo-community-frontend:2.4.1 AS img-frontend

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
        postgresql-16 redis-server nginx supervisor jq util-linux procps openssl tzdata python3; \
    rm -rf /var/lib/apt/lists/*

# Chroot services: each upstream image as it ships.
COPY --from=img-api / /opt/rootfs/api/
COPY --from=img-worker / /opt/rootfs/worker/
COPY --from=img-migrator / /opt/rootfs/migrator/
COPY --from=img-keycloak / /opt/rootfs/keycloak/

# The frontend is a static Vite build; the gateway serves it. The runtime
# config upstream's entrypoint writes is fixed (API on the same origin).
COPY --from=img-frontend /usr/share/nginx/html /opt/orkyo-web/
RUN printf 'window.\137\137RUNTIME_CONFIG\137\137 = {\n  "API_BASE_URL": ""\n};\n' > /opt/orkyo-web/__runtime_config.js \
    && chmod -R a+rX /opt/orkyo-web

# Upstream's keycloak-config service: brings the realm in line with
# APP_BASE_URL (redirect URIs) and the release on every start. Taken from the
# release tag that matches the images above; it reads the realm template
# from the Keycloak image itself.
ADD https://raw.githubusercontent.com/Kymr10n/orkyo-community/v2.4.1/release/scripts/keycloak-converge.py /opt/orkyo/keycloak-converge.py
RUN sed -i 's|^REALM_JSON = "/realm.json"|REALM_JSON = "/opt/rootfs/keycloak/opt/keycloak/data/import/realm.json.template"|' /opt/orkyo/keycloak-converge.py \
    && grep -q 'REALM_JSON = "/opt/rootfs/keycloak' /opt/orkyo/keycloak-converge.py

# aio-init reads the Orkyo version (ORKYO_VERSION) from the FROM lines above.
COPY Dockerfile /opt/orkyo/Dockerfile.src
COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="orkyo" \
      org.opencontainers.image.description="Orkyo Community (API, worker, Keycloak, PostgreSQL, Redis, web) in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=600s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/health || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
