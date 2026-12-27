# syntax=docker/dockerfile:1.7
#
# Misago forum in one container. Upstream's misago_docker setup is several
# containers (and still on Misago 0.36 with a Let's Encrypt proxy), so this
# is the 0.39 release tarball on Python with PostgreSQL, Redis, a Celery
# worker, gunicorn and nginx (static files, uploads), all under
# supervisord. icestore_settings.py builds on upstream's own project
# settings with every path in /data and the values from the start script.
#
# Some of upstream's pinned packages (multidict 6.0.4) only build with
# today's GCC when two newer warnings are not errors, hence the CFLAGS.
#
# The Python tag below is moved by the daily bumper; MISAGO_VERSION is the
# GitHub tag, bumped by hand together with docker/misago/VERSION.

# auto-update: keep-minor
FROM python:3.12.16-slim-trixie

ARG MISAGO_VERSION=0.39.6

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      postgresql redis-server nginx supervisor openssl curl tzdata ca-certificates libjpeg62-turbo libopenjp2-7 \
 && rm -rf /var/lib/apt/lists/* \
 && rm -f /etc/nginx/sites-enabled/default

ADD https://github.com/rafalp/Misago/archive/refs/tags/${MISAGO_VERSION}.tar.gz /tmp/misago.tar.gz
WORKDIR /opt/misago
ENV PYTHONUNBUFFERED=1 \
    PYTHONPATH=/opt/misago \
    DJANGO_SETTINGS_MODULE=icestore_settings
COPY icestore_settings.py /opt/misago/icestore_settings.py
RUN tar xzf /tmp/misago.tar.gz --strip-components=1 \
 && rm -rf /tmp/misago.tar.gz frontend misago-admin dev-docs plugins \
 && apt-get update \
 && apt-get install -y --no-install-recommends build-essential libpq-dev libjpeg-dev zlib1g-dev libffi-dev \
 && CFLAGS="-Wno-error=incompatible-pointer-types -Wno-error=int-conversion" \
    pip install --no-cache-dir -r requirements.txt gunicorn==23.0.0 \
 && apt-get purge -y build-essential libpq-dev libjpeg-dev zlib1g-dev libffi-dev \
 && apt-get autoremove -y --purge && rm -rf /var/lib/apt/lists/* \
 && ICESTORE_BUILD=1 python manage.py collectstatic --noinput -v0 \
 && useradd --system --home /opt/misago misago

COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/misago-svc
COPY setup.py /opt/icestore/setup.py
COPY nginx.conf /etc/nginx/conf.d/misago.conf
COPY supervisord.conf /etc/supervisor/supervisord.conf
RUN chmod 755 /usr/local/bin/icestore-init /usr/local/bin/misago-svc /usr/local/lib/icestore/*.sh

LABEL org.opencontainers.image.source="https://github.com/HSinghHira/IceStore" \
      org.opencontainers.image.description="Misago forum with PostgreSQL, Redis and Celery in one container"

EXPOSE 8080
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fs -o /dev/null http://127.0.0.1:8080/ || exit 1
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/supervisord.conf"]
