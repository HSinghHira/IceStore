# syntax=docker/dockerfile:1.7
#
# Algernon for IceStore.
#
# Upstream's Docker Hub image is amd64 only and has no version tags, so the
# server is built here from one release tag of github.com/xyproto/algernon,
# the way upstream's containers/prod/Containerfile does it (a static Go
# build from the vendored modules).
#
# To update, change ALGERNON_REF below (and x-casaos.version in the compose
# file), bump docker/algernon/VERSION and rebuild.

ARG ALGERNON_REF=v1.19.3

FROM alpine:3.25.1
ARG ALGERNON_REF

# Go toolchain only for the build; removed again in the same layer.
COPY --from=golang:1.27.5-alpine /usr/local/go /usr/local/go

ADD https://github.com/xyproto/algernon/archive/refs/tags/${ALGERNON_REF}.tar.gz /tmp/src.tar.gz
RUN set -eux; \
    apk add --no-cache ca-certificates tzdata wget; \
    mkdir -p /tmp/src; \
    tar -xzf /tmp/src.tar.gz -C /tmp/src --strip-components=1; \
    cd /tmp/src; \
    GOTOOLCHAIN=local GOOS=linux CGO_ENABLED=0 /usr/local/go/bin/go build \
      -mod=vendor -trimpath -ldflags="-w -s" -o /usr/local/bin/algernon .; \
    test -x /usr/local/bin/algernon; \
    mkdir -p /usr/share/algernon; \
    cp -a samples /usr/share/algernon/samples; \
    cp LICENSE /usr/share/algernon/LICENSE; \
    rm -rf /tmp/src /tmp/src.tar.gz /usr/local/go /root/go /root/.cache

COPY welcome/ /usr/share/algernon/welcome/
COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="algernon" \
      org.opencontainers.image.description="Algernon web server (Lua, Markdown, HTTP/2), built from upstream source" \
      org.opencontainers.image.version="${ALGERNON_REF}" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /srv/algernon
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:3000/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
