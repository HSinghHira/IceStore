# syntax=docker/dockerfile:1.7
#
# Redlib for IceStore.
#
# Upstream publishes its image on quay.io with only `latest` and per-commit
# tags, so this image installs one pinned release binary instead, the same
# way upstream's own Dockerfile does (Alpine plus the static musl build from
# the GitHub release).
#
# To update, change REDLIB_REF below (and x-casaos.version in the compose
# file), bump docker/redlib/VERSION and rebuild.

ARG REDLIB_REF=v0.40.0

FROM alpine:3.25.1
ARG REDLIB_REF
ARG TARGETARCH

RUN set -eux; \
    apk add --no-cache ca-certificates curl tzdata; \
    case "$TARGETARCH" in \
      amd64) target=x86_64-unknown-linux-musl ;; \
      arm64) target=aarch64-unknown-linux-musl ;; \
      *) echo "unsupported arch $TARGETARCH"; exit 1 ;; \
    esac; \
    curl -fsSL "https://github.com/redlib-org/redlib/releases/download/${REDLIB_REF}/redlib-${target}.tar.gz" \
      | tar -xz -C /usr/local/bin/ redlib; \
    chmod 755 /usr/local/bin/redlib; \
    adduser -D -H -h /nonexistent -s /sbin/nologin redlib

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="redlib" \
      org.opencontainers.image.description="Redlib private Reddit front-end, release binary on Alpine" \
      org.opencontainers.image.version="${REDLIB_REF}" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

USER redlib
EXPOSE 8080
HEALTHCHECK --interval=1m --timeout=5s --start-period=20s --retries=3 \
  CMD wget --spider -q http://127.0.0.1:8080/settings || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
