# syntax=docker/dockerfile:1.7
#
# Documize Community in one container: upstream publishes no image, only a
# static release binary, so this is the release binary on Debian with
# PostgreSQL 17 (Documize needs a database with full-text search) and
# supervisord. One start script makes the JWT salt and the database
# password on first start; everything lives in /data.
#
# The version below is the GitHub release; bump DOCUMIZE_VERSION and
# docker/documize/VERSION together.

FROM debian:13.8-slim

ARG DOCUMIZE_VERSION=v5.14.0
ARG TARGETARCH

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      postgresql-17 supervisor ca-certificates curl openssl tzdata \
 && rm -rf /var/lib/apt/lists/*

ADD --chmod=755 https://github.com/documize/community/releases/download/${DOCUMIZE_VERSION}/documize-community-linux-${TARGETARCH} /usr/local/bin/documize
RUN useradd --system --home /data --shell /usr/sbin/nologin documize \
 && /usr/local/bin/documize --help 2>&1 | head -1

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/documize-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/documize-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="documize" \
      org.opencontainers.image.description="Documize Community release binary with PostgreSQL 17 in one container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=90s --retries=5 \
  CMD curl -fs -o /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["supervisord", "-n", "-c", "/etc/supervisor/icestore.conf"]
