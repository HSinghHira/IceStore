# syntax=docker/dockerfile:1.7
#
# OpenNVR all-in-one. CI runs ../_common/capture-meta.sh first (it fills ./meta).
# Shared files come from docker/_common, so build with:
#   docker buildx build --build-context common=docker/_common docker/opennvr
# The daily bumper (update-upstream.yml) moves the tags below.
#
# Services inside (upstream docker-compose.yml, standard stack):
#   postgres   built-in (PGDG postgresql-15, the major of upstream's postgres:15-alpine)
#   nats       built-in (nats-server binary: the platform event bus on 4222)
#   natsapps   built-in (the same binary: the apps bus on 4223, a leaf of nats)
#   mediamtx   built-in (mediamtx binary: RTSP/HLS/WebRTC, recordings)
#   yolo       chroot   (ghcr.io/open-nvr/yolov8-adapter, AI adapter on 9002)
#   core       chroot   (ghcr.io/open-nvr/core: web UI + API on 8000 and
#                        KAI-C on 8100, under the image's own supervisord)
#   detect     chroot   (ghcr.io/open-nvr/detect-pipeline, live detection)
#   gateway    built-in (nginx on 8080, replaces upstream's nginx + TLS edge)

FROM ghcr.io/open-nvr/core:0.1.13 AS img-core
FROM ghcr.io/open-nvr/detect-pipeline:0.1.13 AS img-detect
FROM ghcr.io/open-nvr/yolov8-adapter:0.1.13 AS img-yolo

# The default YOLO26n ONNX weights (upstream's yolov8-weights-init image).
# auto-update: hold (tag names the model, not a release; upstream pins this one)
FROM ghcr.io/open-nvr/yolov8-weights:v8.4.0-yolo26n AS weights

# auto-update: hold (OpenNVR pins MediaMTX 1.15.5 and its mediamtx.yml is written for it)
FROM bluenviron/mediamtx:1.15.5 AS mediamtx-bin

# auto-update: keep-major (upstream runs nats:2-alpine)
FROM nats:2.15.4-alpine AS nats-bin

FROM debian:bookworm-slim AS bins
COPY --from=mediamtx-bin /mediamtx /r/mediamtx
COPY --from=nats-bin /usr/local/bin/nats-server /r/nats-server
COPY --from=weights /yolo26n.onnx /r/yolo26n.onnx
RUN set -eu; \
    install -D -m 0755 /r/mediamtx /out/usr/local/bin/mediamtx; \
    install -D -m 0755 /r/nats-server /out/usr/local/bin/nats-server; \
    install -D -m 0644 /r/yolo26n.onnx /out/opt/opennvr/weights/yolo26n.onnx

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
        postgresql-15 nginx supervisor jq util-linux procps openssl tzdata; \
    rm -rf /var/lib/apt/lists/*; \
    # MediaMTX runs as uid 1000, the same uid as the core image's "opennvr"
    # user, so both can write and delete recordings (upstream does the same).
    groupadd -g 1000 opennvr; useradd -u 1000 -g 1000 -M -d /nonexistent -s /usr/sbin/nologin opennvr; \
    # MediaMTX records to ./app/recordings from /, and core reads the same
    # path in its chroot; both point at /data/recordings.
    mkdir -p /app /var/lib/opennvr; \
    ln -s /data/recordings /app/recordings; \
    ln -s /data/nats-auth /var/lib/opennvr/nats

COPY --from=bins /out/ /

# Chroot services: the whole upstream filesystems.
COPY --from=img-core / /opt/rootfs/core/
COPY --from=img-detect / /opt/rootfs/detect/
COPY --from=img-yolo / /opt/rootfs/yolo/

# The core image runs its API and KAI-C under its own supervisord, logging to
# files. This copy of upstream's file logs both to stdout instead, so they
# reach the container log with a [core] prefix.
COPY core-supervisord.conf /opt/rootfs/core/etc/supervisor/conf.d/supervisord.conf

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY mediamtx.yml /etc/opennvr/mediamtx.yml
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="opennvr" \
      org.opencontainers.image.description="OpenNVR network video recorder with AI detection in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080 7289/tcp 7289/udp
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/health || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
