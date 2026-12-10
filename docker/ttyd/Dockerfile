# syntax=docker/dockerfile:1.7
#
# ttyd, as upstream ships it (Ubuntu 24.04 with tini and ttyd), plus:
#   - a few everyday terminal tools (curl, nano, less, ping, git, ssh client);
#   - one IceStore start script that gives every install its own sign-in
#     password (made on first start, kept in /root/.icestore), so the
#     terminal is never open to anyone on the network.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM tsl0922/ttyd:1.7.8

RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates curl nano less \
      iputils-ping git openssh-client && \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="ttyd" \
      org.opencontainers.image.description="ttyd web terminal with a per-install sign-in password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 7681
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
