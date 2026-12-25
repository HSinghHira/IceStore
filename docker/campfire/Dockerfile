# syntax=docker/dockerfile:1.7
#
# Campfire (37signals ONCE), as upstream ships it, plus one IceStore start
# script:
#   - SECRET_KEY_BASE and the Web Push (VAPID) key pair are made once per
#     install with upstream's own script/admin/generate-secrets and kept in
#     /rails/storage. Upstream needs them set by hand.
#   - The ZimaOS bind folder is root-owned; the script gives it to 1000:1000
#     (upstream's user) and then runs bin/boot as that user.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/basecamp/once-campfire:1.11.0

USER root
COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="campfire" \
      org.opencontainers.image.description="Campfire with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["bin/boot"]
