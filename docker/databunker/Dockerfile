# syntax=docker/dockerfile:1.7
#
# Databunker, as upstream ships it (scratch + busybox, SQLite), plus one
# IceStore start script. Upstream's run.sh prints the master key once on
# the first start and then needs DATABUNKER_MASTERKEY on every later start,
# or the server stops. This script keeps the master key and the root token
# from the first start in /databunker/data, hands the key to Databunker on
# every start and shows the root token in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM securitybunker/databunker:0.8.45

# The image has busybox but only a few applet links; make them all, so the
# start script and the shared helpers find sed, grep, mkdir ...
USER 0:0
RUN ["/bin/busybox", "--install", "-s", "/bin"]

COPY icestore-init.sh /databunker/bin/icestore-init.sh
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /databunker/bin/icestore-init.sh /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="databunker" \
      org.opencontainers.image.description="Databunker that keeps its master key between restarts" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/bin/sh", "/databunker/bin/icestore-init.sh"]
CMD []
