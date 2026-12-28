# syntax=docker/dockerfile:1.7
#
# SportTracker, as upstream ships it, plus:
#   - PostgreSQL 17 (Debian's package) and supervisord, so the database
#     upstream runs as a second container lives in the same one;
#   - one IceStore start script that runs PostgreSQL inside, writes settings.json from the app settings, and keeps the admin password SportTracker makes on its first start in /data.
#
# The daily bumper (update-upstream.yml) moves the tag below.

# The web libraries (webpack bundle) are built from the same source in
# a Node stage.
# auto-update: keep-major
FROM node:26.15.1-slim AS img-npm
ARG SPORTTRACKER_VERSION=v2.4.0
ADD https://codeload.github.com/deadlocker8/SportTracker/tar.gz/refs/tags/${SPORTTRACKER_VERSION} /tmp/st.tar.gz
RUN mkdir -p /opt/SportTracker \
 && tar -xzf /tmp/st.tar.gz -C /opt/SportTracker --strip-components=1 \
 && mkdir -p /opt/SportTracker/sporttracker/static/js/libs \
 && cd /opt/SportTracker/js \
 && npm ci \
 && npm run build

# auto-update: keep-minor
FROM python:3.14.11-slim-trixie

USER 0:0
RUN mkdir -p /etc/postgresql-common/createcluster.d \
 && echo "create_main_cluster = false" > /etc/postgresql-common/createcluster.d/icestore.conf \
 && apt-get update \
 && apt-get install -y --no-install-recommends postgresql-17 supervisor util-linux openssl tzdata curl bash ca-certificates \
 && rm -rf /var/lib/apt/lists/*
# SportTracker from the release's source (upstream publishes no image):
# its Python packages with Poetry, the web libraries from the img-npm stage.
ARG SPORTTRACKER_VERSION=v2.4.0
ADD https://codeload.github.com/deadlocker8/SportTracker/tar.gz/refs/tags/${SPORTTRACKER_VERSION} /tmp/st.tar.gz
RUN mkdir -p /opt/SportTracker \
 && tar -xzf /tmp/st.tar.gz -C /opt/SportTracker --strip-components=1 \
 && rm /tmp/st.tar.gz \
 && apt-get update \
 && apt-get install -y --no-install-recommends gcc libc-dev python3-dev libstdc++6 \
 && pip install --no-cache-dir poetry \
 && cd /opt/SportTracker \
 && POETRY_VIRTUALENVS_IN_PROJECT=true poetry install --without dev --no-interaction \
 && ln -s /opt/SportTracker/.venv /opt/SportTracker/myvenv \
 && pip uninstall -y poetry \
 && apt-get purge -y --auto-remove gcc libc-dev python3-dev \
 && rm -rf /var/lib/apt/lists/* /root/.cache \
 && ln -s /data/files /opt/SportTracker/data \
 && useradd --system --home-dir /opt/SportTracker --shell /usr/sbin/nologin sporttracker
COPY --from=img-npm /opt/SportTracker/sporttracker/static/js/libs/ /opt/SportTracker/sporttracker/static/js/libs/
COPY run.sh /usr/local/bin/sporttracker-run
RUN chmod +x /usr/local/bin/sporttracker-run

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/sporttracker-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/sporttracker-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="sporttracker" \
      org.opencontainers.image.description="SportTracker with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 10022
STOPSIGNAL SIGTERM

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
