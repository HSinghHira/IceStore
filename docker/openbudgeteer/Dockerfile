# syntax=docker/dockerfile:1.7
#
# OpenBudgeteer, as upstream ships it, plus:
#   - PostgreSQL and Redis under supervisord, so the database and cache
#     upstream runs as separate containers live in the same one;
#   - one IceStore start script that gives every install its own database
#     password and sign-in password (made on the first start, kept in /data)
#     and prints the login in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM axelander/openbudgeteer:1.11.3

USER root
RUN apt-get update && apt-get install -y --no-install-recommends util-linux openssl curl ca-certificates tzdata supervisor postgresql postgresql-contrib redis-server && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/openbudgeteer-svc
COPY supervisord.conf /etc/icestore-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/openbudgeteer-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="openbudgeteer" \
      org.opencontainers.image.description="OpenBudgeteer with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
