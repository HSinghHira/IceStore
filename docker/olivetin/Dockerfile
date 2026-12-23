# syntax=docker/dockerfile:1.7
#
# OliveTin, as upstream ships it, plus one IceStore start script. OliveTin
# stops with "No base config file found" when /config is an empty folder,
# which is what ZimaOS mounts on first install. The start script copies
# upstream's example config.yaml (and its entity files) into /config when
# it has none, hands the folder to OliveTin's user and starts OliveTin as
# that user.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM jamesread/olivetin:3000.24.3

USER root
RUN cp -a /config /opt/olivetin-config.dist
COPY icestore-start.sh /usr/local/bin/icestore-start
RUN chmod +x /usr/local/bin/icestore-start

LABEL org.opencontainers.image.title="olivetin" \
      org.opencontainers.image.description="OliveTin that starts with upstream's example config on an empty folder" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 1337
VOLUME ["/config"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:1337/readyz || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-start"]
CMD ["/usr/bin/OliveTin"]
