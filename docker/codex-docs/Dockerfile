# syntax=docker/dockerfile:1.7
#
# CodeX Docs, as upstream ships it, plus one IceStore start script. Upstream's
# config has the same admin password and token secret for everyone
# ("secretpassword" / "supersecret"); the start script makes both per
# install, keeps them in /data and passes them in through CodeX Docs' own
# APP_CONFIG_* environment overrides.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/codex-team/codex.docs:v2.3.4

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN apk add --no-cache bash openssl \
 && chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="codex-docs" \
      org.opencontainers.image.description="CodeX Docs with a per-install admin password and secret" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

HEALTHCHECK --interval=60s --timeout=10s --start-period=60s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:3000/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["node", "dist/backend/app.js"]
