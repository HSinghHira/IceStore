# syntax=docker/dockerfile:1.7
#
# Gerrit Code Review, as upstream ships it (the official Ubuntu image with
# the GerritForge package and its out-of-the-box setup), plus one IceStore
# start script that:
#   - copies upstream's etc/ (gerrit.config with the out-of-the-box setup)
#     into an empty etc folder, which a bind mount would otherwise hide;
#   - hands the folders ZimaOS makes as root to the gerrit user;
#   - sets the web address (CANONICAL_WEB_URL) and the SSH address shown in
#     clone commands (sshd.advertisedAddress) to the published ports;
# then runs upstream's entrypoint as the gerrit user, as upstream does.
# Gerrit's first start (init) makes the SSH host keys and secure.config
# itself, so every install has its own.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM gerritcodereview/gerrit:3.15.0-ubuntu26

USER root
RUN cp -a /var/gerrit/etc /var/gerrit/etc.dist

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="gerrit" \
      org.opencontainers.image.description="Gerrit Code Review for bind-mounted folders, with its web and SSH addresses set from the app settings" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080 29418
HEALTHCHECK --interval=60s --timeout=10s --start-period=300s --retries=5 \
  CMD bash -c '</dev/tcp/127.0.0.1/8080' || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/entrypoint.sh"]
