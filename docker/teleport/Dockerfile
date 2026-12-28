# syntax=docker/dockerfile:1.7
#
# Teleport, as upstream ships it (the distroless image), plus BusyBox for a
# shell and one IceStore start script that writes the config (cluster name,
# public address, one web port with TLS routing) and makes the first admin's
# invite link on the first start.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM public.ecr.aws/gravitational/teleport-distroless:19.1.0

USER 0:0
# The image has no shell; BusyBox gives the start script one.
COPY --from=busybox:1.38.0-musl /bin/busybox /bin/busybox
RUN ["/bin/busybox", "--install", "-s", "/bin"]
COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="teleport" \
      org.opencontainers.image.description="Teleport with a generated config and a first-admin invite" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 3080
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/bin/dumb-init", "/usr/local/bin/teleport", "start", "-c", "/etc/teleport/teleport.yaml"]
