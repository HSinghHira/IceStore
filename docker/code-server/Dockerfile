# syntax=docker/dockerfile:1.7
#
# code-server, as upstream ships it, plus one IceStore start script. The
# folder ZimaOS makes for /home/coder belongs to root, so the script gives
# it to coder (1000), makes a sign-in password for this install, prints it
# in a CREDENTIALS box and starts upstream's entrypoint as coder.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM codercom/code-server:4.151.0

USER root
RUN apt-get update && apt-get install -y --no-install-recommends util-linux openssl curl ca-certificates tzdata && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="code-server" \
      org.opencontainers.image.description="code-server with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
