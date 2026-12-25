# syntax=docker/dockerfile:1.7
#
# LibrePhotos in one container. Upstream runs the backend, the web app,
# an nginx proxy and PostgreSQL as four containers. Here PostgreSQL 17
# comes from apt, the backend (Django, its job queue and its AI helper
# services) runs from its own image's files, and the gateway serves the web
# app's files and does the proxy's job, including the protected media and
# original-photo downloads the backend hands to it. aio-init.sh makes the
# Django secret and the admin password on the first start.
#
# CI runs ../_common/capture-meta.sh first (it fills ./meta). The daily
# bumper (update-upstream.yml) moves the tags below.

FROM reallibrephotos/librephotos:2026w25 AS img-backend
FROM reallibrephotos/librephotos-frontend:2026w25 AS img-frontend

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
        postgresql-17 nginx supervisor jq util-linux procps openssl tzdata curl ca-certificates; \
    rm -rf /var/lib/apt/lists/*

COPY --from=img-backend / /opt/rootfs/backend/

# The web app is static files; the gateway serves them.
COPY --from=img-frontend /web /opt/librephotos-web

# Upstream's exif service uses the old PyExifTool API; see exif_compat.py.
COPY exif_compat.py /opt/rootfs/backend/code/service/exif/exif_compat.py
RUN f=/opt/rootfs/backend/code/service/exif/main.py && grep -q 'et.start()' $f && grep -q 'et.get_tag(tag, file)' $f && sed -i -e 's/et\.start()/et.run()/' -e 's/et\.get_tag(tag, file)/_get_tag(et, tag, file)/' -e 's/^import exiftool$/import exiftool\nfrom exif_compat import get_tag as _get_tag/' $f && grep -q '_get_tag(et, tag, file)' $f

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="librephotos" \
      org.opencontainers.image.description="LibrePhotos in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=900s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/api/sitesettings/ || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
