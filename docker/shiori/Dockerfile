# syntax=docker/dockerfile:1.7
#
# Shiori, as upstream ships it (one Go program on scratch), plus BusyBox
# for a shell and one IceStore start script. Upstream makes the account
# shiori / gopher on first start; the start script changes that password to
# one made for this install, and makes SHIORI_HTTP_SECRET_KEY once so
# sign-ins last across restarts.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/go-shiori/shiori:v1.8.0
USER 0:0

COPY --from=busybox:1.38.0-musl /bin/busybox /bin/busybox
RUN ["/bin/busybox", "mkdir", "-p", "/usr/local/bin", "/usr/local/lib/icestore", "/tmp", "/shiori"]
RUN ["/bin/busybox", "--install", "-s", "/usr/local/bin"]
RUN ["/bin/busybox", "sh", "-c", "[ -e /bin/sh ] || ln -s /bin/busybox /bin/sh; chmod 1777 /tmp"]

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/busybox", "chmod", "+x", "/usr/local/bin/icestore-init", "/usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="shiori" \
      org.opencontainers.image.description="Shiori with a per-install password and secret key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    AIO_CRED_FILE=/tmp/icestore-credentials
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/bin/shiori", "server"]
