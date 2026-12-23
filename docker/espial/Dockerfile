# syntax=docker/dockerfile:1.7
#
# Espial, as upstream ships it, plus a start script that on first start
# creates the database and the first user with a per-install password, and
# keeps a per-install session key in /app/data so sign-ins survive updates.
# Upstream's image has a tiny BusyBox (no od, tr, grep); a full one goes in
# /usr/local/bin for the start script, and as /bin/sh.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM jonschoning/espial:0.0.42

COPY --from=busybox:1.38.0-musl /bin/busybox /usr/local/bin/busybox
RUN ["/usr/local/bin/busybox","--install","-s","/usr/local/bin"]
# Upstream's sh has $((...)) turned off, which the CREDENTIALS script needs.
RUN ["/usr/local/bin/busybox","ln","-sf","/usr/local/bin/busybox","/bin/sh"]
COPY icestore-start.sh /usr/local/bin/icestore-start
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-start /usr/local/lib/icestore/credentials.sh

ENV PORT=3000 \
    SQLITE_DATABASE=/app/data/espial.sqlite3

LABEL org.opencontainers.image.title="espial" \
      org.opencontainers.image.description="Espial with its first user and session key made per install" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 3000
VOLUME /app/data
HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:3000/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-start"]
CMD ["./espial","+RTS","-T"]
