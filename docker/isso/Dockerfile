# syntax=docker/dockerfile:1.7
#
# Isso, as upstream ships it, plus one IceStore start script that writes
# /config/isso.cfg from the app settings on every start (the site address,
# moderation, email, guard rules ...), gives every install its own admin
# password and hash salt (kept in /config/.icestore-secrets) and prints the
# admin login in a CREDENTIALS box. Upstream's image reads only a config
# file, so without this nothing could be set from ZimaOS.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/isso-comments/isso:0.14.0

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY isso-config.py /usr/local/lib/icestore/isso-config.py
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

ENV ISSO_SETTINGS=/config/isso.cfg

LABEL org.opencontainers.image.title="isso" \
      org.opencontainers.image.description="Isso comment server, configured from environment variables, with a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/isso/bin/gunicorn", "-b", "0.0.0.0:8080", "-w", "4", "--preload", "--worker-tmp-dir", "/dev/shm", "isso.run"]
