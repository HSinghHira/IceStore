# Request Inbox for IceStore: upstream's image plus a start script.
#
# The API ships a fixed JWT secret and JTI salt as defaults (they sign the
# sign-in tokens used when GitHub or Google sign-in is turned on), so the
# start script makes this install's own on first start and keeps them in the
# data folder. The ENV lines are upstream's docker-compose.yml settings for a
# self-hosted server (Badger database in /app/data, not the hosted
# DynamoDB setup).
FROM ghcr.io/jesusnoseq/request-inbox:1.2.0

ENV API_MODE=server \
    API_HTTP_PORT=8080 \
    DB_ENGINE=badger \
    DB_BADGER_PATH=/app/data \
    GIN_MODE=release \
    CORS_ALLOW_ORIGINS=http://localhost \
    ENABLE_PRINT_CONFIG=false \
    ENABLE_LISTING_PUBLIC_INBOX=true \
    ENABLE_CALLBACK_URL_VALIDATION=false \
    CALLBACK_ALLOW_PUBLIC_IPS=true \
    CALLBACK_ALLOW_PRIVATE_IPS=true \
    CALLBACK_ALLOW_LOOPBACK_IPS=true \
    CALLBACK_ALLOW_LINK_LOCAL_IPS=true \
    ENABLE_CALLBACK_FOLLOW_REDIRECTS=false \
    ENABLED_MONITORING=false \
    LOG_LEVEL=INFO

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
  CMD wget -q --spider http://127.0.0.1/api/v1/health || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
