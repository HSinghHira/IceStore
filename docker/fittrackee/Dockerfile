# syntax=docker/dockerfile:1.7
#
# FitTrackee, as upstream ships it, plus:
#   - PostgreSQL 18 with PostGIS (Alpine's packages; upstream's compose file
#     runs postgis/postgis:18) and supervisord, so the database upstream runs
#     as a second container lives in the same one;
#   - the sign-in cookie's Secure flag follows UI_URL (see below);
#   - one IceStore start script that makes the secret key, the database
#     password and the first admin (owner) password on first start, keeps
#     them in /data and prints the login in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM fittrackee/fittrackee:v1.4.0

USER root
RUN apk add --no-cache postgresql18 postgresql18-contrib postgresql18-client postgis \
      supervisor setpriv openssl tzdata bash sed curl
# Upstream's production settings always mark the sign-in cookies Secure, so
# browsers drop them on plain http (how ZimaOS apps open). Read the flag from
# JWT_COOKIE_SECURE instead; the start script sets it from UI_URL.
RUN grep -q '^    JWT_COOKIE_SECURE = True$' /usr/src/app/fittrackee/config.py && \
    sed -i 's/^    JWT_COOKIE_SECURE = True$/    JWT_COOKIE_SECURE = os.getenv("JWT_COOKIE_SECURE", "true").lower() == "true"/' \
      /usr/src/app/fittrackee/config.py && \
    grep -q '^import os' /usr/src/app/fittrackee/config.py

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/fittrackee-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/fittrackee-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="fittrackee" \
      org.opencontainers.image.description="FitTrackee with PostgreSQL and PostGIS inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV FLASK_APP=fittrackee FLASK_SKIP_DOTENV=1 \
    UPLOAD_FOLDER=/data/uploads STATICMAP_CACHE_DIR=/data/staticmap_cache \
    APP_LOG=/data/logs/fittrackee.log GUNICORN_LOG=/data/logs/gunicorn.log
EXPOSE 5000
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS http://127.0.0.1:5000/api/check-db >/dev/null || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
