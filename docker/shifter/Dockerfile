# syntax=docker/dockerfile:1.7
#
# Shifter, as upstream ships it, plus one IceStore start script that makes
# Django's SECRET_KEY on first start (kept in /home/app/web/db), so no secret
# is written in the app settings.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/tobysuch/shifter:0.10.1

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="shifter" \
      org.opencontainers.image.description="Shifter with a per-install Django secret key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /home/app/web
ENTRYPOINT ["/usr/local/bin/icestore-init", "/home/app/web/entrypoint.sh"]
CMD ["sh", "-c", "exec gunicorn shifter.wsgi:application --bind 0.0.0.0:8000 --worker-class gthread --workers ${GUNICORN_WORKERS:-2} --threads ${GUNICORN_THREADS:-8} --timeout ${GUNICORN_TIMEOUT:-600}"]
