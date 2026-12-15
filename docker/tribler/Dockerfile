# syntax=docker/dockerfile:1.7
#
# Tribler, as upstream ships it (the x64 .deb on Ubuntu), run headless as a
# server, plus one IceStore start script that:
#   - gives every install its own API key (the web page needs it),
#   - makes the web page reachable from other devices: Tribler only listens
#     on 127.0.0.1 inside the container, so socat forwards port 8080 to it,
#   - prints the address with the key in the CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/tribler/tribler:v8.4.2

USER root
RUN apt-get update \
 && apt-get install -y --no-install-recommends socat \
 && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh \
 && mkdir -p /state /home/ubuntu/Downloads

# Upstream points TMPDIR at a host folder for its tray icon; there is none
# here. HOME stays ubuntu's so the default download folder is
# /home/ubuntu/Downloads (the volume). TSTATEDIR keeps Tribler's state in
# /state (the other volume).
ENV TMPDIR=/tmp \
    HOME=/home/ubuntu \
    TSTATEDIR=/state \
    CORE_API_PORT=8085

LABEL org.opencontainers.image.title="tribler" \
      org.opencontainers.image.description="Tribler headless with its web page on port 8080 and a per-install API key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/share/tribler/tribler", "--server"]
