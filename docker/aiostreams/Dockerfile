# syntax=docker/dockerfile:1.7
#
# AIOStreams, as upstream ships it, plus one IceStore start script that gives
# every install its own SECRET_KEY (encrypts the saved add-on setups) and an
# admin login for the dashboard, kept in /app/data, and fills BASE_URL from
# PUBLIC_URL. Upstream's image is distroless (only a tiny sh and wget), so a
# static busybox is added for the script.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM viren070/aiostreams:v2.39.0

COPY --from=busybox:1.38.0-musl /bin/busybox /bin/busybox
RUN ["/bin/busybox", "--install", "-s", "/bin"]

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/busybox", "sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="aiostreams" \
      org.opencontainers.image.description="AIOStreams with a per-install secret key and dashboard login" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/app/packages/server/dist/server.js"]
