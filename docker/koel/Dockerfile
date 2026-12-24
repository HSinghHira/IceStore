# syntax=docker/dockerfile:1.7
#
# Koel, as upstream ships it, plus one IceStore start script that keeps
# Koel's .env (with the app key koel:init makes on the first start) and its
# SQLite database in /data, and gives the bind folders to www-data.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM phanan/koel:10.0.0

USER root
RUN apt-get update && apt-get install -y --no-install-recommends util-linux openssl curl ca-certificates tzdata && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="koel" \
      org.opencontainers.image.description="Koel with SQLite and its settings kept in /data" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
