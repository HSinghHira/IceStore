# syntax=docker/dockerfile:1.7
#
# Gogs, from upstream's next-generation image (the default image from Gogs
# 0.16 on), plus one IceStore start script. The image runs as git (1000:1000)
# but ZimaOS makes the data folder as root, so the script starts as root,
# hands /data to git, writes a first app.ini with this install's own
# SECRET_KEY, SQLite and the built-in SSH server, then runs Gogs as git.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM gogs/gogs:next-0.14.4

USER 0:0
RUN apk add --no-cache su-exec openssl

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="gogs" \
      org.opencontainers.image.description="Gogs with a per-install secret key and a ready first config" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/app/gogs/gogs", "web"]
