# syntax=docker/dockerfile:1.7
#
# S3 Orchestrator for IceStore: upstream's image plus rclone, so it works on
# the first start. S3 Orchestrator refuses to start without at least one
# storage backend, so rclone's built-in S3 server ("rclone serve s3") runs
# beside it on 127.0.0.1 and gives it one local backend: a folder in /data.
# Cloud backends (R2, B2, OCI, AWS, MinIO, ...) are added to
# /data/config.yaml later. One start script:
#   - makes /data/config.yaml on the first start, with this install's own
#     root keypair, dashboard session secret, local backend keys and a first
#     bucket ("files") with its own keypair (kept in /data/secrets.env);
#   - starts rclone, then exec's upstream's s3-orchestrator, both as
#     upstream's appuser (uid 10001).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/afreidah/s3-orchestrator:v0.192.6

USER root
RUN apk add --no-cache openssl su-exec curl tzdata
COPY --from=rclone/rclone:1.76.1 /usr/local/bin/rclone /usr/local/bin/rclone
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="s3-orchestrator" \
      org.opencontainers.image.description="S3 Orchestrator with a local rclone backend and per-install keys" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 9000
HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=5 \
  CMD wget -qO- http://127.0.0.1:9000/health/ready || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["s3-orchestrator", "-config", "/data/config.yaml"]
