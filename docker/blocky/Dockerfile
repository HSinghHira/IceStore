# syntax=docker/dockerfile:1.7
#
# Blocky, as upstream ships it (spx01/blocky), plus one IceStore start script
# that writes a starter config.yml (ad blocking on, Cloudflare and Quad9 as
# upstream) into the data folder on first start, and runs Blocky with it.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM spx01/blocky:v0.39.0

USER 0:0
# The upstream image has no shell, so a static busybox is added for the
# start script.
COPY --from=busybox:1.38.0-musl /bin/busybox /bin/busybox
RUN ["/bin/busybox", "--install", "-s", "/bin"]
COPY config.yml /usr/local/share/icestore/config.yml
# Upstream sets BLOCKY_CONFIG_FILE=/app/config.yml; keep it in the data folder.
ENV BLOCKY_CONFIG_FILE=/app/data/config.yml
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="blocky" \
      org.opencontainers.image.description="Blocky with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/app/blocky"]
