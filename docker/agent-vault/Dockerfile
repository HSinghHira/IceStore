# Agent Vault, as upstream ships it, plus one IceStore start script that gives
# every install its own master password (made on first start, kept in the
# data folder). Upstream's server asks for one on a terminal when the variable
# is empty, which a container without a terminal can't answer.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM infisical/agent-vault:0.40.2

USER 0:0
COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="agent-vault" \
      org.opencontainers.image.description="Agent Vault with a per-install master password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["server", "--host", "0.0.0.0", "--port", "14321"]
