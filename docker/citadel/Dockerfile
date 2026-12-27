# syntax=docker/dockerfile:1.7
#
# Citadel, as upstream ships it, plus:
#   - PostgreSQL 19 (Citadel refuses any other major), copied whole from the
#     official Alpine image into /opt/pg and run with its own libraries, so
#     it keeps working when the Citadel base moves to a newer Alpine;
#   - supervisord, so the database upstream runs as a second container
#     lives in the same one;
#   - one IceStore start script that gives every install its own database
#     password (made on first start, kept in /data).
#
# The daily bumper (update-upstream.yml) moves the tags below.

# auto-update: keep-major (Citadel needs PostgreSQL 19)
FROM postgres:19.0-alpine3.25 AS img-postgres

FROM ghcr.io/citadel-p/citadel:0.3.2

USER root
RUN apk add --no-cache supervisor openssl tzdata bash \
 && adduser -D -H -u 70 -h /var/lib/postgresql postgres

COPY --from=img-postgres / /opt/pg/
# PostgreSQL's ICU looks for its data in /usr/share/icu.
RUN [ ! -e /usr/share/icu ] && ln -s /opt/pg/usr/share/icu /usr/share/icu
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/citadel-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/citadel-svc /usr/local/lib/icestore/credentials.sh \
 && LD_LIBRARY_PATH=/opt/pg/usr/local/lib:/opt/pg/usr/lib:/opt/pg/lib /opt/pg/usr/local/bin/postgres --version

LABEL org.opencontainers.image.title="citadel" \
      org.opencontainers.image.description="Citadel with PostgreSQL 19 inside and a per-install database password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8000
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD ["/usr/local/bin/citadel-entrypoint", "healthcheck"]

ENTRYPOINT ["/sbin/tini", "--", "/usr/local/bin/icestore-init"]
CMD []
