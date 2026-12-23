# syntax=docker/dockerfile:1.7
#
# Wiki-Go, as upstream ships it, plus one IceStore start script that, on
# the first start:
#   - lets Wiki-Go write its default config.yaml, then replaces the
#     default admin / admin login with a per-install password (bcrypt from
#     htpasswd) and prints it in a CREDENTIALS box;
#   - turns on allow_insecure_cookies, which upstream says plain-http
#     installs need or sign-in fails (ZimaOS apps open over http).
# It also hands /wiki/data to Wiki-Go's user and runs Wiki-Go as that user.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM leomoonstudios/wiki-go:1.10.0

USER root
# util-linux setpriv (BusyBox's cannot change users) and htpasswd for bcrypt.
RUN apk add --no-cache setpriv apache2-utils
COPY icestore-start.sh /usr/local/bin/icestore-start
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-start /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="wiki-go" \
      org.opencontainers.image.description="Wiki-Go with a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
VOLUME ["/wiki/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-start"]
CMD ["./wiki-go"]
