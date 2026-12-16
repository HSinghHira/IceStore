# syntax=docker/dockerfile:1.7
#
# Arcane, as upstream ships it, plus one IceStore start script that gives
# every install its own encryption key and first admin password (made on
# first start, kept in the data folder, the password shown in the
# CREDENTIALS box). Upstream's image has no shell, so a static busybox is
# added for the script.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM getarcaneapp/manager:v3.3.1

USER 0:0
COPY --from=busybox:1.38.0-musl /bin/busybox /bin/busybox
RUN ["/bin/busybox", "--install", "-s", "/bin"]

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="arcane" \
      org.opencontainers.image.description="Arcane with a per-install encryption key and admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /app
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["./arcane"]
