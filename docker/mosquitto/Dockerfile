# syntax=docker/dockerfile:1.7
#
# Eclipse Mosquitto, as upstream ships it, plus one IceStore start script:
# on the first start it writes a mosquitto.conf that listens on every
# address (MQTT on 1883, MQTT over WebSockets on 9001) with sign-in on, and
# makes this install's password. Upstream's image only listens on localhost
# until you write a config yourself.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM eclipse-mosquitto:2.1.4-alpine

RUN apk add --no-cache openssl
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="mosquitto" \
      org.opencontainers.image.description="Eclipse Mosquitto with a ready config and a per-install password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/sbin/mosquitto", "-c", "/mosquitto/config/mosquitto.conf"]
