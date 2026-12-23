# syntax=docker/dockerfile:1.7
#
# Local Content Share for IceStore. Upstream publishes only a moving :main
# image, so this one is built from the binary of one release tag, which
# keeps installs on a known version. It is a single Go program that keeps
# its snippets and files in /app/data.
#
# To update, change LCS_REF below (and x-casaos.version in the compose
# file), bump docker/local-content-share/VERSION and rebuild.

ARG LCS_REF=v37

FROM debian:13.8-slim
ARG LCS_REF
ARG TARGETARCH

RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates tzdata wget \
 && rm -rf /var/lib/apt/lists/*
ADD --chmod=755 https://github.com/Tanq16/local-content-share/releases/download/${LCS_REF}/local-content-share-linux-${TARGETARCH} /app/local-content-share

LABEL org.opencontainers.image.title="local-content-share" \
      org.opencontainers.image.description="Local Content Share, built from one upstream release" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /app
RUN mkdir -p /app/data
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=20s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/ || exit 1
COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/app/local-content-share"]
