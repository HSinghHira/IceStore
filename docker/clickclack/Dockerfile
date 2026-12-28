# syntax=docker/dockerfile:1.7
#
# ClickClack has no published Docker image. This builds one from upstream's
# release binary (the server with the web app embedded) on Alpine, the same
# base upstream's own Dockerfile uses, plus one IceStore start script that
# creates the first account with a per-install password, and a small nginx
# in front that lets the sign-in cookie work over plain http on your network.
#
# Upstream releases a Linux server archive for amd64 only.

ARG CLICKCLACK_VERSION=0.13.0

FROM alpine:3.25.1
ARG CLICKCLACK_VERSION

RUN apk add --no-cache ca-certificates tzdata su-exec nginx \
 && adduser -D -H -u 10001 clickclack
ADD https://github.com/openclaw/clickclack/releases/download/v${CLICKCLACK_VERSION}/clickclack_${CLICKCLACK_VERSION}_linux_amd64.tar.gz /tmp/clickclack.tgz
RUN mkdir -p /tmp/cc && tar -xzf /tmp/clickclack.tgz -C /tmp/cc \
 && install -m 0755 "$(find /tmp/cc -type f -name clickclack | head -n1)" /usr/local/bin/clickclack \
 && rm -rf /tmp/cc /tmp/clickclack.tgz \
 && mkdir -p /app/data

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="clickclack" \
      org.opencontainers.image.description="ClickClack ${CLICKCLACK_VERSION} (release binary) with a per-install first account" \
      org.opencontainers.image.version="${CLICKCLACK_VERSION}" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV CLICKCLACK_DATA=/app/data
WORKDIR /app
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
