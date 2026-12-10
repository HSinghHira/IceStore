# syntax=docker/dockerfile:1.7
#
# Traggo, as upstream ships it (a single Go program on scratch), plus BusyBox
# for a shell and one IceStore start script that sets the first admin
# password to one made for this install instead of upstream's admin/admin.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM traggo/server:0.8.3

COPY --from=busybox:1.38.0-musl /bin/busybox /bin/busybox
RUN ["/bin/busybox", "mkdir", "-p", "/usr/local/bin", "/usr/local/lib/icestore", "/tmp", "/opt/traggo/data"]
RUN ["/bin/busybox", "--install", "-s", "/usr/local/bin"]
RUN ["/bin/busybox", "sh", "-c", "[ -e /bin/sh ] || ln -s /bin/busybox /bin/sh; chmod 1777 /tmp"]

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/busybox", "chmod", "+x", "/usr/local/bin/icestore-init", "/usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="traggo" \
      org.opencontainers.image.description="Traggo with a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    AIO_CRED_FILE=/tmp/icestore-credentials
USER 0:0
WORKDIR /opt/traggo
EXPOSE 3030
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["./traggo"]
