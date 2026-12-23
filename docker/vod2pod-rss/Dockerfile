# syntax=docker/dockerfile:1.7
#
# vod2pod-rss, as upstream ships it, plus Redis from Debian in the same
# container. Upstream runs Redis as a second container only as a cache
# for feeds and the transcode state; here it listens on 127.0.0.1 and
# keeps its file in /data.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM madiele/vod2pod-rss:1.3.0

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends redis-server curl; \
    rm -rf /var/lib/apt/lists/*

COPY icestore-start.sh /usr/local/bin/icestore-start
RUN chmod +x /usr/local/bin/icestore-start

LABEL org.opencontainers.image.title="vod2pod-rss" \
      org.opencontainers.image.description="vod2pod-rss with Redis inside" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV REDIS_ADDRESS=127.0.0.1 REDIS_PORT=6379
EXPOSE 8080
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-start"]
CMD ["vod2pod"]
