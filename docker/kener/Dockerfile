# syntax=docker/dockerfile:1.7
#
# Kener, as upstream ships it, plus:
#   - Redis (Alpine's package), which Kener 4 needs and upstream runs as a
#     second container, started inside this one;
#   - one IceStore start script that gives every install its own
#     KENER_SECRET_KEY (made on first start, kept in /app/database).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM rajnandan1/kener:v4.2.2

USER root
RUN apk add --no-cache redis su-exec

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="kener" \
      org.opencontainers.image.description="Kener with Redis inside and a per-install secret key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["node", "build/main.js"]
