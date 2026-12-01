# syntax=docker/dockerfile:1.7
#
# Scrabble (github.com/acidvegas/scrabble) for IceStore, built from one
# release tag the way upstream's own Dockerfile does it (upstream publishes
# no image), plus a small start script that makes /data writable for the
# app user (ZimaOS creates the bind folder as root) before dropping to it.
#
# To update: change SCRABBLE_REF below and x-casaos.version in
# Apps/scrabble/docker-compose.yml, bump docker/scrabble/VERSION.

ARG SCRABBLE_REF=v1.0.0

# Same base as upstream's Dockerfile (python:3.12-alpine), pinned.
# auto-update: keep-minor
FROM python:3.12.16-alpine

ARG SCRABBLE_REF
ADD https://github.com/acidvegas/scrabble/archive/refs/tags/${SCRABBLE_REF}.tar.gz /tmp/src.tar.gz

WORKDIR /app
RUN set -eux; \
    apk add --no-cache su-exec; \
    mkdir -p /tmp/src; \
    tar -xzf /tmp/src.tar.gz -C /tmp/src --strip-components=1; \
    python3 -m pip install --no-cache-dir --upgrade pip; \
    # zope.interface (a gevent dependency) has no musl wheel: pure-python build, as upstream.
    PURE_PYTHON=1 python3 -m pip install --no-cache-dir --only-binary :all: --no-binary zope.interface -r /tmp/src/requirements.txt; \
    cp -a /tmp/src/scrabble/. /app/; \
    test -f /app/app.py; \
    rm -rf /tmp/src /tmp/src.tar.gz /root/.cache; \
    adduser -D -u 10001 app; \
    mkdir -p /data; chown app:app /data

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

ENV SCRABBLE_DATA_DIR=/data PYTHONUNBUFFERED=1
EXPOSE 1337

LABEL org.opencontainers.image.title="scrabble" \
      org.opencontainers.image.description="Self-hosted multiplayer Scrabble for IceStore" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["gunicorn", "--worker-class", "gevent", "--workers", "1", "--worker-connections", "1000", "--graceful-timeout", "5", "--bind", "0.0.0.0:1337", "app:app"]
