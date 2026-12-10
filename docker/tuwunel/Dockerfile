# syntax=docker/dockerfile:1.7
#
# Tuwunel, as upstream ships it, plus one IceStore start script that gives
# every install its own registration token (made on first start, kept in
# /var/lib/tuwunel/icestore) and checks the server name before the first
# start. Upstream's image has no shell, so a static busybox is added.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM jevolk/tuwunel:v2.1.0

COPY --from=busybox:1.38.0-musl /bin/busybox /bin/busybox
RUN ["/bin/busybox", "--install", "-s", "/bin"]

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/busybox", "sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="tuwunel" \
      org.opencontainers.image.description="Tuwunel Matrix homeserver with a per-install registration token" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

USER 0:0
EXPOSE 6167
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["tuwunel"]
