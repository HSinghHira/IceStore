# syntax=docker/dockerfile:1.7
#
# Music Assistant server, as upstream ships it, plus one IceStore start
# script that puts the web page on port 7652. The app runs on the host
# network, as upstream requires for speaker discovery (mDNS, AirPlay,
# Chromecast, Sonos), so Docker can't move the port; Music Assistant reads
# it from /data/settings.json (core.webserver bind_port). The script sets it
# when the file doesn't name a port yet, then starts upstream's entrypoint.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/music-assistant/server:2.11.1

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="music-assistant" \
      org.opencontainers.image.description="Music Assistant server with its web page on port 7652 for the host network" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/bin/tini", "-s", "--", "/usr/local/bin/icestore-init"]
CMD ["/usr/local/bin/entrypoint.sh", "--data-dir", "/data", "--cache-dir", "/data/.cache"]
