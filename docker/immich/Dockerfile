# syntax=docker/dockerfile:1.7
#
# Immich, from upstream's immich-server image, plus:
#   - PostgreSQL 14 with pgvector and VectorChord 0.4.3, the versions
#     upstream's ghcr.io/immich-app/postgres:14-vectorchord0.4.3 image has;
#   - Redis for the job queues;
#   - the machine learning service from upstream's immich-machine-learning
#     image (its Python and virtualenv, copied in);
#   - supervisord to run them, and one IceStore start script that makes the
#     database password for this install.
#
# The daily bumper (update-upstream.yml) moves the tag below.

# The machine learning service upstream runs as its own container. Its
# Python, virtualenv and code are copied into the server image below; it
# moves with the server tag.
FROM ghcr.io/immich-app/immich-machine-learning:v2.7.5 AS img-ml

FROM ghcr.io/immich-app/immich-server:v2.7.5

USER root
# Upstream purges the openssl package, which removes /usr/lib/ssl, so TLS
# can't find the CA store and the https PostgreSQL source fails to verify.
# Reinstall it from Debian's plain-http mirror first.
RUN (apt-get update || true) && apt-get install -y --no-install-recommends openssl ca-certificates \
 && apt-get update && apt-get install -y --no-install-recommends util-linux openssl curl ca-certificates tzdata supervisor postgresql-14 postgresql-14-pgvector redis-server libgl1 libglib2.0-0 libgomp1 && rm -rf /var/lib/apt/lists/*
ARG TARGETARCH
RUN curl -fsSL -o /tmp/vchord.deb https://github.com/tensorchord/VectorChord/releases/download/0.4.3/postgresql-14-vchord_0.4.3-1_${TARGETARCH}.deb && apt-get install -y /tmp/vchord.deb && rm /tmp/vchord.deb

# Machine learning: upstream's Python 3.11, virtualenv and code.
COPY --from=img-ml /usr/local/bin/python3.11 /usr/local/bin/python3.11
COPY --from=img-ml /usr/local/lib/python3.11/ /usr/local/lib/python3.11/
COPY --from=img-ml /usr/local/lib/libpython3.11.so.1.0 /usr/local/lib/
COPY --from=img-ml /opt/venv/ /opt/venv/
COPY --from=img-ml /usr/src/immich_ml/ /usr/src/immich_ml/
RUN ln -sf python3.11 /usr/local/bin/python3 && ldconfig && cd /usr/src && PYTHONPATH=/usr/src /opt/venv/bin/python -c 'import immich_ml.main, onnxruntime'

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/immich-svc
COPY supervisord.conf /etc/icestore-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/immich-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="immich" \
      org.opencontainers.image.description="Immich with PostgreSQL, Redis, machine learning and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
