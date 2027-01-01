# syntax=docker/dockerfile:1.7
#
# Onetime Secret, as upstream ships it, plus:
#   - Redis (Debian's package; upstream runs it as a second container) and
#     supervisord, so the data store lives in the same container, listening
#     on 127.0.0.1 only;
#   - one IceStore start script that makes the SECRET key on first start
#     (kept in /data; losing it makes stored secrets unreadable).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM onetimesecret/onetimesecret:v0.27.2

USER root
RUN apt-get update \
 && apt-get install -y --no-install-recommends redis-server supervisor openssl \
 && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/ots-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/ots-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="onetimesecret" \
      org.opencontainers.image.description="Onetime Secret with Redis inside and a per-install secret key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /app
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=10s --start-period=90s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:3000/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
