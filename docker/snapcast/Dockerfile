# syntax=docker/dockerfile:1.7
#
# Snapcast, as upstream ships it (debian), plus one IceStore start script
# that installs Debian's snapserver with the Snapweb control page and starts it
# with a named pipe in /data as the default audio source.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM debian:13.8-slim

USER 0:0
# Snapcast publishes no image; Debian's snapserver package is used, with
# Snapweb (the control page) from its own release, since Debian only ships a
# placeholder page. To update Snapweb, change SNAPWEB_REF.
ARG SNAPWEB_REF=v0.9.3
RUN apt-get update \
 && apt-get install -y --no-install-recommends snapserver ca-certificates curl unzip \
 && rm -rf /var/lib/apt/lists/*
ADD https://github.com/badaix/snapweb/releases/download/${SNAPWEB_REF}/snapweb.zip /tmp/snapweb.zip
RUN rm -rf /usr/share/snapserver/snapweb \
 && mkdir -p /usr/share/snapserver/snapweb \
 && unzip -q /tmp/snapweb.zip -d /usr/share/snapserver/snapweb \
 && rm -f /tmp/snapweb.zip \
 && test -f /usr/share/snapserver/snapweb/index.html
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="snapcast" \
      org.opencontainers.image.description="Snapcast with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["snapserver", "-c", "/tmp/snapserver.conf"]
