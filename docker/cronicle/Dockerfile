# syntax=docker/dockerfile:1.7
#
# Cronicle (soulteary's Docker build), plus:
#   - data and logs kept in one /data folder (symlinks from /opt/cronicle);
#   - the first start sets Cronicle up, then replaces its default admin/admin
#     account with a per-install password shown in the CREDENTIALS box;
#   - a per-install secret_key (used to sign worker traffic and API calls)
#     instead of the one in the image.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM soulteary/cronicle:0.9.150

RUN set -eux; cd /opt/cronicle; \
    mkdir -p /data; \
    rm -rf data logs; \
    ln -s /data/data data; \
    ln -s /data/logs logs; \
    apk add --no-cache openssl curl
COPY icestore-start.sh /usr/local/bin/icestore-start
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-start /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="cronicle" \
      org.opencontainers.image.description="Cronicle with data in /data and a per-install admin password and secret key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 3012
VOLUME /data
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:3012/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-start"]
CMD ["node","bin/docker-entrypoint.js"]
