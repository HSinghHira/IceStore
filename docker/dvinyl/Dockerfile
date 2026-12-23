# syntax=docker/dockerfile:1.7
#
# DVinyl, as upstream ships it, plus one start script that makes the two
# secrets DVinyl refuses to start without (PASSJWT and SESSION_SECRET) and
# a setup token for its first-run page, keeps them in the data folder and
# prints the setup token in the log, so nobody else on the network can
# claim the first admin account before you do.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM kyonew/dvinyl:4.0.1

COPY icestore-start.sh /usr/local/bin/icestore-start
RUN chmod +x /usr/local/bin/icestore-start

LABEL org.opencontainers.image.title="dvinyl" \
      org.opencontainers.image.description="DVinyl with per-install secrets and a setup token" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:3099/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-start"]
CMD ["node", "--import", "tsx", "app.ts"]
