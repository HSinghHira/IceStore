# syntax=docker/dockerfile:1.7
#
# ThingsBoard with its own PostgreSQL (upstream's tb-postgres image), plus
# one IceStore start script. The folder ZimaOS makes for /data belongs to
# root, so the script gives it to the thingsboard user and then starts
# upstream's start-tb.sh as that user.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM thingsboard/tb-postgres:4.2.1.1

USER root
RUN apt-get update && apt-get install -y --no-install-recommends util-linux openssl curl ca-certificates tzdata && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="thingsboard" \
      org.opencontainers.image.description="ThingsBoard with the data folder owner fixed on start" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
