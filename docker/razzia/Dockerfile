# syntax=docker/dockerfile:1.7
#
# Razzia, as upstream ships it, plus one IceStore start script that gives
# every install its own manager password (made on first start, kept in the
# config folder) and a session secret that survives restarts, and prints
# the login in a CREDENTIALS box. Upstream refuses every manager sign-in
# while MANAGER_PASSWORD is empty.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ralex91/razzia:4.1.3

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="Razzia" \
      org.opencontainers.image.description="Razzia with a per-install manager password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

# The script ends with upstream's own command (s6-svscan /etc/s6), which
# starts nginx and the socket server and applies PUID/PGID.
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["s6-svscan", "/etc/s6"]
