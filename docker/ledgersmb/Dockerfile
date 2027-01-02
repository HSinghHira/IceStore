# syntax=docker/dockerfile:1.7
#
# LedgerSMB, as upstream ships it (s6-overlay, Starman and nginx), plus:
#   - PostgreSQL as one more s6 service, so the database upstream runs as a
#     second container lives in the same one;
#   - one IceStore start script that makes the PostgreSQL superuser and a
#     database admin role for setup.pl on the first start (password kept in
#     /data) and prints the login in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ledgersmb/ledgersmb:1.13.10

USER root
RUN apt-get update && apt-get install -y --no-install-recommends util-linux openssl curl ca-certificates tzdata postgresql postgresql-contrib && rm -rf /var/lib/apt/lists/*
COPY s6/ /etc/s6-overlay/s6-rc.d/
RUN chmod +x /etc/s6-overlay/s6-rc.d/icestore-postgres/run && touch /etc/s6-overlay/s6-rc.d/user/contents.d/icestore-postgres

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="ledgersmb" \
      org.opencontainers.image.description="LedgerSMB with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
