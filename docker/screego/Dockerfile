# syntax=docker/dockerfile:1.7
#
# Screego, as upstream ships it, plus one IceStore start script that makes
# this install's cookie secret and an "admin" login (kept in /data), and
# keeps Screego starting while SCREEGO_EXTERNAL_IP is still the placeholder.
# Upstream's image is FROM scratch (no shell), so a static busybox is added
# for the script.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM screego/server:1.12.6

USER 0:0
COPY --from=busybox:1.38.0-musl /bin/busybox /bin/busybox
RUN ["/bin/busybox", "--install", "-s", "/bin"]

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="screego" \
      org.opencontainers.image.description="Screego with a per-install secret and admin login" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

# Runs as root so it can write the bind-mounted data folder ZimaOS makes.
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["serve"]
