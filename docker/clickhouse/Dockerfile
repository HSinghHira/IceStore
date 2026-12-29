# syntax=docker/dockerfile:1.7
#
# ClickHouse, as upstream ships it (clickhouse/clickhouse-server), plus one IceStore start script
# that gives every install its own password for the default user (made on
# first start, kept in /var/lib/clickhouse) and prints it in a CREDENTIALS box.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM clickhouse/clickhouse-server:26.12.11.7

# The upstream image has no shell, so a static busybox is added for the
# start script (sh, sed, awk, wget for the CREDENTIALS banner).
USER 0:0
COPY --from=busybox:1.38.0-musl /bin/busybox /bin/busybox
RUN ["/bin/busybox", "--install", "-s", "/bin"]

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="clickhouse" \
      org.opencontainers.image.description="ClickHouse with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/bin/clickhouse", "docker-init"]
