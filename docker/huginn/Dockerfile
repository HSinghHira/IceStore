# syntax=docker/dockerfile:1.7
#
# Huginn (multi-process image: web, jobs and a built-in MySQL), as upstream
# ships it, plus one IceStore start script that gives every install its own
# Rails secret, MySQL password, admin password and sign-up invitation code
# (made on first start, kept in /icestore), and makes the bind folders
# writable for upstream's user (1001). Then it runs upstream's /scripts/init
# as that user.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM huginn/huginn:v2026.11.30

USER root
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="huginn" \
      org.opencontainers.image.description="Huginn with its built-in MySQL and per-install secrets, admin password and invitation code" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 3000
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/scripts/init"]
