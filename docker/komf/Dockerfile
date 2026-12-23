# syntax=docker/dockerfile:1.7
#
# Komf, as upstream ships it, plus one IceStore start script: Komf will not
# start without /config/application.yml, so the script writes a starter one
# on the first start. Everything else is set on Komf's own web page or with
# the KOMF_* variables.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM sndxr/komf:2.1.0

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="komf" \
      org.opencontainers.image.description="Komf with a starter config, ready on the first start" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["java", "-jar", "komf-app-1.0.0-SNAPSHOT-all.jar"]
