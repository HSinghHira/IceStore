# syntax=docker/dockerfile:1.7
#
# Kubo (IPFS), as upstream ships it, plus one start-up hook in upstream's own
# /container-init.d that:
#   - lets the Web UI call the API when you open it at your ZimaOS IP (Kubo
#     only allows localhost by default);
#   - moves the swarm port to 7072, the port the app publishes, so peers are
#     told the right one.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ipfs/kubo:v0.43.2

COPY 001-icestore.sh /container-init.d/001-icestore.sh

LABEL org.opencontainers.image.title="kubo" \
      org.opencontainers.image.description="Kubo IPFS node with its Web UI usable over the network" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

# Upstream's own entrypoint and command, stated here so it is clear nothing
# else runs first: container_daemon runs the /container-init.d hooks.
ENTRYPOINT ["/sbin/tini", "--", "/usr/local/bin/start_ipfs"]
CMD ["daemon", "--migrate=true", "--agent-version-suffix=docker"]
