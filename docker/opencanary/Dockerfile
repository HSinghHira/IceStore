# syntax=docker/dockerfile:1.7
#
# OpenCanary, as Thinkst ships it, plus one IceStore start script. Upstream
# stops at once when it finds no config file, and its own compose file mounts
# one from the host. The start script writes a ready-to-use config into /data
# on first start (FTP, HTTP, SSH and Telnet decoys on, events logged to
# /data/opencanary.log), adds the alert settings from the app's variables,
# and then runs upstream's opencanaryd.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM thinkst/opencanary:0.9.10

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY icestore-config.py /usr/local/lib/icestore/icestore-config.py
RUN chmod +x /usr/local/bin/icestore-init

# opencanaryd writes its pid here; the healthcheck asks whether it still runs
# (a request to a decoy would be logged as an attack).
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
    CMD [ -s /var/run/opencanaryd.pid ] && kill -0 "$(cat /var/run/opencanaryd.pid)" || exit 1

LABEL org.opencontainers.image.title="opencanary" \
      org.opencontainers.image.description="OpenCanary honeypot with a ready-made config in /data and alert settings from variables" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /opencanary
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["--dev", "--uid=nobody", "--gid=nogroup"]
