# syntax=docker/dockerfile:1.7
#
# Dozzle, as upstream ships it (one Go program on scratch), plus BusyBox
# for a shell and one IceStore start script. Dozzle shows the logs of every
# container on ZimaOS, and those logs hold other apps' first passwords, so
# sign-in is on from the first start: the start script makes users.yml
# with an admin and a password made for this install.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM amir20/dozzle:v11.6.1
USER 0:0

COPY --from=busybox:1.38.0-musl /bin/busybox /bin/busybox
RUN ["/bin/busybox", "mkdir", "-p", "/usr/local/bin", "/usr/local/lib/icestore", "/tmp", "/data"]
RUN ["/bin/busybox", "--install", "-s", "/usr/local/bin"]
RUN ["/bin/busybox", "sh", "-c", "[ -e /bin/sh ] || ln -s /bin/busybox /bin/sh; chmod 1777 /tmp"]

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/busybox", "chmod", "+x", "/usr/local/bin/icestore-init", "/usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="dozzle" \
      org.opencontainers.image.description="Dozzle with sign-in on and a per-install admin" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    AIO_CRED_FILE=/tmp/icestore-credentials
WORKDIR /
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/dozzle"]
