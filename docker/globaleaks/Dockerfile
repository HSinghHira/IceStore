# syntax=docker/dockerfile:1.7
#
# GlobaLeaks, as upstream ships it, plus one IceStore start script. The
# folder ZimaOS makes for /var/globaleaks belongs to root, so the script
# gives it to globaleaks (1000) and then starts upstream's command as it.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM globaleaks/globaleaks:v5.0.101

USER root
RUN apt-get update && apt-get install -y --no-install-recommends util-linux openssl curl ca-certificates tzdata && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="globaleaks" \
      org.opencontainers.image.description="GlobaLeaks with the data folder owner fixed on start" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
