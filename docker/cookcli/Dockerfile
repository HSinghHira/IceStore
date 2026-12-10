# syntax=docker/dockerfile:1.7
#
# CookCLI's recipe server, as upstream ships it, plus one IceStore start
# script that keeps the server's users and cookie key in /config and adds a
# first user with a password made for this install, so sign-in is on from
# the first start (upstream's container is open to everyone until a user
# is added by hand).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/cooklang/cookcli:0.42.0

USER root
# setpriv drops back to the image's user; Debian slim may lack it.
RUN command -v setpriv >/dev/null || { apt-get update \
     && (apt-get install -y --no-install-recommends setpriv || apt-get install -y --no-install-recommends util-linux) \
     && rm -rf /var/lib/apt/lists/*; } \
 && command -v setpriv
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="cookcli" \
      org.opencontainers.image.description="CookCLI recipe server with sign-in on from the first start" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV XDG_CONFIG_HOME=/config \
    COOK_USERS_FILE=/config/cook/users.toml \
    AIO_CRED_FILE=/tmp/icestore-credentials
EXPOSE 9080
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/local/bin/docker-entrypoint.sh", "cook", "server", "/recipes", "--host"]
