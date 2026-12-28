# syntax=docker/dockerfile:1.7
#
# Woodpecker server, as upstream ships it (Alpine variant), plus:
#   - the agent binary from upstream's agent image, so one container runs the
#     server and a built-in agent that uses this machine's Docker;
#   - one IceStore start script that makes the agent secret on the first start.
#
# The daily bumper (update-upstream.yml) moves both tags below.

FROM woodpeckerci/woodpecker-agent:v3.21.0-alpine AS img-agent

FROM woodpeckerci/woodpecker-server:v3.21.0-alpine

USER 0:0
RUN apk add --no-cache su-exec
COPY --from=img-agent /bin/woodpecker-agent /bin/woodpecker-agent
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="woodpecker" \
      org.opencontainers.image.description="Woodpecker CI server with a built-in agent and a per-install agent secret" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8000 9000
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
