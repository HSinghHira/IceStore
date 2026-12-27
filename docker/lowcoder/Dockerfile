# syntax=docker/dockerfile:1.7
#
# Lowcoder, as upstream ships it (lowcoderorg/lowcoder-ce), plus one IceStore start script
# that gives every install its own database encryption password, salt and API
# key secret (made on first start, kept in /lowcoder-stacks).
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lowcoderorg/lowcoder-ce:3.0.2

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="lowcoder" \
      org.opencontainers.image.description="Lowcoder with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/bin/sh", "/lowcoder/entrypoint.sh", "/usr/bin/supervisord", "-n", "-c", "/lowcoder/etc/supervisord.conf"]
