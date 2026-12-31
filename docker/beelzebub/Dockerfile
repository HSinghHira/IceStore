# syntax=docker/dockerfile:1.7
#
# Beelzebub, as upstream ships it (m4r10/beelzebub), plus one IceStore start script
# that copies upstream example decoys (web 401, SSH, Telnet and MySQL) into the
# data folder on first start and runs Beelzebub with them, logging to
# /data/logs.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM m4r10/beelzebub:v3.10.4

USER 0:0
# The upstream image is FROM scratch, so a static busybox is added for the
# start script.
COPY --from=busybox:1.38.0-musl /bin/busybox /bin/busybox
RUN ["/bin/busybox", "--install", "-s", "/bin"]
COPY configurations /usr/local/share/icestore/configurations
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="beelzebub" \
      org.opencontainers.image.description="Beelzebub with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/main", "run", "--conf-core", "/data/configurations/beelzebub.yaml", "--conf-services", "/data/configurations/services/"]
