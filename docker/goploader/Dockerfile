# syntax=docker/dockerfile:1.7
#
# Goploader for IceStore.
#
# Upstream publishes no image (its Dockerfile is built by hand with
# `make docker`), so the server is built here from one release tag of
# github.com/depado/goploader the way upstream's Dockerfile does it, and put
# on Alpine with a start script. The start script writes conf.yml from the
# app settings on every start, so upstream's one-time web setup page is not
# needed, and keeps the database and the uploaded files in /data.
#
# To update, change GOPLOADER_REF below (and x-casaos.version in the compose
# file), bump docker/goploader/VERSION and rebuild.

ARG GOPLOADER_REF=v1.0.3

FROM golang:1.27.5-alpine3.25 AS img-golang

FROM img-golang AS build
ARG GOPLOADER_REF
RUN apk add --no-cache git
ADD https://github.com/depado/goploader/archive/refs/tags/${GOPLOADER_REF}.tar.gz /tmp/src.tar.gz
RUN set -eux; \
    mkdir -p /src; \
    tar -xzf /tmp/src.tar.gz -C /src --strip-components=1; \
    cd /src; \
    go mod download; \
    CGO_ENABLED=0 go build -trimpath -ldflags '-s -w' -o /out/gpldr ./server

FROM alpine:3.25.1
RUN apk add --no-cache su-exec tzdata ca-certificates \
 && addgroup -g 1000 gpldr && adduser -u 1000 -G gpldr -s /sbin/nologin -D -H gpldr
COPY --from=build /out/gpldr /usr/local/bin/gpldr
COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="goploader" \
      org.opencontainers.image.description="Goploader server built from source, configured from the app settings" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /data
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=20s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
