# syntax=docker/dockerfile:1.7
#
# Mopidy (from PyPI) with the Iris web player and the local, MPD, TuneIn and
# podcast extensions, on Debian's GStreamer, plus Icecast so what Mopidy plays
# becomes a stream you can open in a browser or a radio app. One IceStore start
# script writes mopidy.conf and Icecast's settings with passwords made for
# this install; supervisord runs Icecast, Mopidy and the library scan.

FROM debian:trixie-slim

# Mopidy 3: the Iris web player does not work with Mopidy 4 yet (it imports
# mopidy.models.serialize, which Mopidy 4 removed).
ARG MOPIDY_VERSION=3.4.2
ENV DEBIAN_FRONTEND=noninteractive
RUN printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d && chmod +x /usr/sbin/policy-rc.d \
 && apt-get update \
 && apt-get install -y --no-install-recommends python3 python3-venv python3-gi python3-gst-1.0 \
      gir1.2-gstreamer-1.0 gir1.2-gst-plugins-base-1.0 gstreamer1.0-plugins-base gstreamer1.0-plugins-good \
      gstreamer1.0-plugins-ugly gstreamer1.0-plugins-bad gstreamer1.0-libav gstreamer1.0-tools \
      icecast2 supervisor openssl ca-certificates curl tzdata util-linux \
 && rm -rf /var/lib/apt/lists/* \
 && python3 -m venv --system-site-packages /opt/mopidy \
 && /opt/mopidy/bin/pip install --no-cache-dir "setuptools<81" "Mopidy==${MOPIDY_VERSION}" Mopidy-Iris==3.70.0 \
      Mopidy-Local==3.3.0 Mopidy-MPD==3.3.0 Mopidy-TuneIn==1.1.0 Mopidy-Podcast==3.1.1 \
 && useradd --system --home-dir /data --shell /usr/sbin/nologin --groups audio mopidy

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY supervisord.conf /etc/mopidy-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="mopidy" \
      org.opencontainers.image.description="Mopidy with Iris and an Icecast stream" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 6680 8000
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["supervisord", "-n", "-c", "/etc/mopidy-supervisord.conf"]
