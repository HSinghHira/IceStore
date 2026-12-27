# syntax=docker/dockerfile:1.7
#
# Prometheus, as upstream ships it, plus one IceStore start script that keeps
# prometheus.yml in the data folder (copied from upstream's example on first
# start), so you can edit it in the Files app, and turns on the reload API.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM prom/prometheus:v3.17.0

USER root
COPY icestore-init.sh /usr/local/bin/icestore-init
RUN ["/bin/chmod", "+x", "/usr/local/bin/icestore-init"]

LABEL org.opencontainers.image.title="prometheus" \
      org.opencontainers.image.description="Prometheus with its config file in the data folder" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /prometheus
ENTRYPOINT ["/usr/local/bin/icestore-init"]
