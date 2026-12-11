# syntax=docker/dockerfile:1.7
#
# Rustrak, as upstream ships it (one program on distroless), plus BusyBox for
# a shell and one IceStore start script. Upstream wants SESSION_SECRET_KEY
# and a first admin; both are made once per install
# and kept in the data folder. Runs as root so the folders ZimaOS makes are
# writable.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM rustrak/rustrak-server:v0.39.0
USER 0:0

COPY --from=busybox:1.38.0-musl /bin/busybox /bin/busybox
RUN ["/bin/busybox", "mkdir", "-p", "/usr/local/bin", "/usr/local/lib/icestore", "/tmp"]
RUN ["/bin/busybox", "--install", "-s", "/usr/local/bin"]
RUN ["/bin/busybox", "sh", "-c", "[ -e /bin/sh ] || ln -s /bin/busybox /bin/sh; chmod 1777 /tmp"]

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/busybox", "chmod", "+x", "/usr/local/bin/icestore-init", "/usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="rustrak" \
      org.opencontainers.image.description="Rustrak with a per-install session key and admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    AIO_CRED_FILE=/tmp/icestore-credentials \
    INGEST_DIR=/data/ingest \
    RUSTRAK_PLUGINS_DIR=/data/plugins
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/app/rustrak"]
