# syntax=docker/dockerfile:1.7
#
# ChiefOnboarding, as upstream ships it, plus:
#   - PostgreSQL (Debian's apt) and one supervisord, so the database upstream
#     runs as a second container lives in the same one;
#   - one IceStore start script that makes the Django SECRET_KEY and the
#     database password for this install (kept in /data) and wires them up.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM chiefonboarding/chiefonboarding:v2.5.3

RUN apt-get update && apt-get install -y --no-install-recommends postgresql postgresql-contrib \
 && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/chiefonboarding-svc
COPY supervisord.conf /etc/icestore-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/chiefonboarding-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="chiefonboarding" \
      org.opencontainers.image.description="ChiefOnboarding with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /app
EXPOSE 8000
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
