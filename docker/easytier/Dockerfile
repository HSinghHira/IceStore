# syntax=docker/dockerfile:1.7
#
# EasyTier Web Console, as upstream ships it (easytier/easytier), plus one IceStore start script
# that gives the console admin account its own password on first start
# (upstream starts with admin/admin), keeps the database in /app/data and
# prints the login in a CREDENTIALS box.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM easytier/easytier:v2.7.2

USER 0:0
RUN apk add --no-cache argon2 sqlite
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="easytier" \
      org.opencontainers.image.description="EasyTier Web Console with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/sbin/tini", "--", "easytier-web-embed"]
