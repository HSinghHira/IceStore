# syntax=docker/dockerfile:1.7
#
# rustypaste, as upstream ships it (one Rust program on scratch), plus
# BusyBox for a shell and one IceStore start script. Upstream's image has
# no config file, so upstream's own config.toml (v0.18.2) is copied to
# /data/config.toml on the first start, and uploads need a token made for
# this install.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM orhunp/rustypaste:0.18.2
USER 0:0

COPY --from=busybox:1.38.0-musl /bin/busybox /bin/busybox
RUN ["/bin/busybox", "mkdir", "-p", "/usr/local/bin", "/usr/local/lib/icestore", "/usr/share/icestore", "/tmp", "/data"]
RUN ["/bin/busybox", "--install", "-s", "/usr/local/bin"]
RUN ["/bin/busybox", "sh", "-c", "[ -e /bin/sh ] || ln -s /bin/busybox /bin/sh; chmod 1777 /tmp"]

COPY config.toml /usr/share/icestore/config.toml
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/busybox", "chmod", "+x", "/usr/local/bin/icestore-init", "/usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="rustypaste" \
      org.opencontainers.image.description="rustypaste with a config file and a per-install upload token" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    CONFIG=/data/config.toml \
    AIO_CRED_FILE=/tmp/icestore-credentials
WORKDIR /app
EXPOSE 8000
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["./rustypaste"]
