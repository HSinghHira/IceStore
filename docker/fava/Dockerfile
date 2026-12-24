# syntax=docker/dockerfile:1.7
#
# Fava, as upstream ships it, plus one IceStore start script that makes an
# empty Beancount ledger on the first start, so the app opens instead of
# stopping with "file not found".
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM yegle/fava:v1.30

# Upstream's image has no shell; a static busybox runs the start script.
USER 0:0
COPY --from=busybox:1.38.0-musl /bin/busybox /bin/busybox
RUN ["/bin/busybox", "--install", "-s", "/bin"]

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN ["/bin/busybox", "chmod", "+x", "/usr/local/bin/icestore-init"]

LABEL org.opencontainers.image.title="fava" \
      org.opencontainers.image.description="Fava with a starter Beancount ledger on first start" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["fava"]
