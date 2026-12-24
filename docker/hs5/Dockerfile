# syntax=docker/dockerfile:1.7
#
# HS5 for IceStore. Upstream's image only has a moving "latest" tag, so this
# takes the static musl binary of one release (amd64 or arm64) and adds a
# start script that makes this install's root password (also the root
# secret access key), keeps it in /metadata and shows it in a CREDENTIALS
# box.
#
# To update HS5, change HS5_VERSION below and x-casaos.version in the
# compose file, and raise docker/hs5/VERSION.

FROM alpine:3.25.1

ARG HS5_VERSION=1.8.0
ARG TARGETARCH

RUN apk add --no-cache xz openssl curl ca-certificates tzdata
ADD https://github.com/uroni/hs5/releases/download/${HS5_VERSION}/hs5-${TARGETARCH}-musl.xz /tmp/hs5.xz
RUN xz -dc /tmp/hs5.xz > /usr/bin/hs5 \
 && rm /tmp/hs5.xz \
 && chmod 755 /usr/bin/hs5 \
 && test -s /usr/bin/hs5

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

ENV HS5_DATA_PATH=/data \
    HS5_METADATA_PATH=/metadata

LABEL org.opencontainers.image.title="hs5" \
      org.opencontainers.image.description="HS5 S3 storage with a per-install root password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /metadata
EXPOSE 80
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/bin/hs5", "run"]
