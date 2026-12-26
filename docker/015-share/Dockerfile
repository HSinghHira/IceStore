# syntax=docker/dockerfile:1.7
#
# 015 in one container: upstream's app image (Caddy, the Go backend and the
# Nuxt web app, Alpine) plus
#   - the queue worker binary from upstream's worker image;
#   - Redis from Alpine, for the queue upstream runs as its own container;
#   - supervisord for the five processes, and a start script that writes
#     config.yaml with per-install secrets on first start, kept in /data.
#
# The daily bumper (update-upstream.yml) moves the tags below.

FROM fudaoyuanicu/015-worker:0.17.0 AS img-worker

FROM fudaoyuanicu/015-app:0.17.0

USER root
RUN apk add --no-cache redis supervisor openssl tzdata

COPY --from=img-worker /bin/worker /bin/worker
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="015" \
      org.opencontainers.image.description="015 file and text sharing: app, worker and Redis in one container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=5 \
  CMD curl --fail --silent http://127.0.0.1/healthz || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["supervisord", "-n", "-c", "/etc/supervisor/icestore.conf"]
