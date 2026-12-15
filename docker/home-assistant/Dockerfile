# syntax=docker/dockerfile:1.7
#
# Home Assistant, as upstream ships it (the Home Assistant Container image),
# plus one IceStore start script that sets Home Assistant's web port to
# 7276. The app runs on the host network, as upstream recommends for device
# discovery, so the port can't be changed by Docker; Home Assistant reads it
# from configuration.yaml (http: server_port). The script writes upstream's
# default configuration with that port on the first start, then starts
# upstream's s6 init.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/home-assistant/home-assistant:2026.12.2

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="home-assistant" \
      org.opencontainers.image.description="Home Assistant with its web port set to 7276 for the host network" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/init"]
