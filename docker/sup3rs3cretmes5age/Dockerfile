# syntax=docker/dockerfile:1.7
#
# sup3rS3cretMes5age for IceStore, in one container. Upstream's image needs a
# HashiCorp Vault next to it; this adds the vault binary from the official
# image and one start script that:
#   - runs Vault (file storage in /data/vault, listening on 127.0.0.1 only);
#   - on the first start initialises it (one unseal key), writes upstream's
#     least-privilege policy and makes a service token with it;
#   - unseals Vault on every start and hands the service token to the app,
#     which runs as upstream's own user.
#
# The daily bumper (update-upstream.yml) moves both tags below.

FROM hashicorp/vault:2.2.3 AS img-vault

FROM algolia/supersecretmessage:0.7.0

USER root
RUN apk add --no-cache su-exec jq curl
COPY --from=img-vault /bin/vault /usr/local/bin/vault
COPY vault.hcl /etc/icestore/vault.hcl
COPY vault-policy.hcl /etc/icestore/vault-policy.hcl
COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="sup3rs3cretmes5age" \
      org.opencontainers.image.description="sup3rS3cretMes5age with HashiCorp Vault inside" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1:8082/health || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/opt/supersecret/sup3rS3cretMes5age"]
