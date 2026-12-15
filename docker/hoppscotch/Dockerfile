# syntax=docker/dockerfile:1.7
#
# Hoppscotch Community Edition, as upstream ships it (the all-in-one image:
# web app, admin dashboard and backend behind Caddy, in subpath mode on one
# port), plus:
#   - PostgreSQL 18 from Alpine, run by supervisord, in place of the
#     database container upstream runs next to it;
#   - one IceStore start script that makes the data encryption key and the
#     database password for each install, runs upstream's database
#     migrations (a manual step upstream) and fills every app address from
#     PUBLIC_URL.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM hoppscotch/hoppscotch:2026.11.1

RUN apk add --no-cache postgresql18 postgresql18-contrib postgresql18-client supervisor setpriv openssl tzdata

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/hoppscotch-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/hoppscotch-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="hoppscotch" \
      org.opencontainers.image.description="Hoppscotch with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV ENABLE_SUBPATH_BASED_ACCESS=true
EXPOSE 80
WORKDIR /dist/backend
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/bin/supervisord", "-n", "-c", "/etc/supervisor/icestore.conf"]
