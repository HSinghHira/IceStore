# syntax=docker/dockerfile:1.7
#
# wger, as upstream ships it (Django served by gunicorn), plus what the
# containers upstream runs next to it would do:
#   - nginx serves /static and /media and passes the rest to gunicorn, as
#     upstream's nginx container does;
#   - SQLite in the data folder instead of the PostgreSQL container (wger
#     supports it; Redis and Celery stay off, which is upstream's default);
#   - one IceStore start script that makes the Django secret key and the JWT
#     keypair for each install, replaces the admin / adminadmin login with a
#     per-install password and starts both under supervisord.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM wger/server:2.7.0

USER root
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends nginx supervisor util-linux; \
    rm -f /etc/nginx/sites-enabled/default; \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY set-admin-password.py /usr/local/lib/icestore/set-admin-password.py
COPY nginx.conf /etc/nginx/conf.d/wger.conf
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

# SQLite and uploads live in /data (the ZimaOS bind folder).
ENV DJANGO_DB_ENGINE=django.db.backends.sqlite3 \
    DJANGO_DB_DATABASE=/data/db/database.sqlite \
    DJANGO_MEDIA_ROOT=/data/media \
    DJANGO_STATIC_ROOT=/home/wger/static \
    DJANGO_DEBUG=False \
    WGER_USE_GUNICORN=True \
    WGER_PORT=8000 \
    NUMBER_OF_PROXIES=1

LABEL org.opencontainers.image.title="wger" \
      org.opencontainers.image.description="wger with nginx and SQLite inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /home/wger/src
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/bin/supervisord", "-n", "-c", "/etc/supervisor/icestore.conf"]
