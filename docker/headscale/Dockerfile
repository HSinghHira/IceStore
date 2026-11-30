# syntax=docker/dockerfile:1.7
#
# Headscale (the self-hosted Tailscale control server) with Headplane (its
# web UI) in one container. The base is upstream's Headplane image; the
# Headscale binary is copied in from upstream's own image. Headplane's
# "proc" integration finds `headscale serve` in the same process list and
# sends it SIGHUP after config changes made in the UI.
#
# Both images are distroless, so a static busybox gives the start script a
# shell, wget for the healthcheck and httpd for the "set the address" page.
#
# The daily bumper (update-upstream.yml) moves both tags below.

FROM headscale/headscale:0.29.8 AS img-headscale

FROM ghcr.io/tale/headplane:0.8.2

USER 0:0
COPY --from=busybox:1.38.0-musl /bin/busybox /bin/busybox
RUN ["/bin/busybox", "--install", "-s", "/bin"]
# Headplane ships a stub /bin/sh ("fake-sh") that --install won't replace.
RUN ["/bin/busybox", "ln", "-sf", "/bin/busybox", "/bin/sh"]

COPY --from=img-headscale /ko-app/headscale /usr/local/bin/headscale
# Headscale's CLI and server look in /etc/headscale; Headplane is pointed at
# the same file. Both live in the data folder.
RUN rm -rf /etc/headscale && ln -s /data/headscale /etc/headscale

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="headscale" \
      org.opencontainers.image.description="Headscale with the Headplane web UI, a per-install API key and cookie secret" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
