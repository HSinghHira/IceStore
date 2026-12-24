# Send for IceStore: upstream's image plus Redis, in one container.
#
# Send keeps file metadata (expiry, download counts, owner tokens) in Redis
# and refuses to work without it, so Redis from Alpine runs beside it under
# supervisord. Uploaded files and the Redis data (append-only file) both
# live in /data. The start script runs as root, fixes ownership, then
# supervisord starts Redis as the redis user and Send as upstream's app user.
FROM registry.gitlab.com/timvisee/send:v3.5.2

USER root
RUN apk add --no-cache redis supervisor tzdata
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY supervisord.conf /etc/supervisor/icestore.conf
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV FILE_DIR=/data/uploads \
    REDIS_HOST=127.0.0.1 \
    REDIS_PORT=6379 \
    DETECT_BASE_URL=true \
    PORT=1443

EXPOSE 1443
HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=5 \
  CMD wget -q --spider http://127.0.0.1:1443/__heartbeat__ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
