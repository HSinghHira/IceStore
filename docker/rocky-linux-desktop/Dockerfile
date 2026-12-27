# syntax=docker/dockerfile:1.7
#
# Rocky Linux Desktop, as Kasm Technologies ships it (kasmweb/rockylinux-9-desktop), plus one IceStore
# start script that makes a password for the web desktop on first start
# (kept in /home/kasm-user/.icestore-secrets.env), hands it to the image as
# VNC_PW and prints the login in a CREDENTIALS box. Then Kasm's own start
# scripts run, unchanged, as kasm-user (uid 1000).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM kasmweb/rockylinux-9-desktop:1.19.0

USER root
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="rocky-linux-desktop" \
      org.opencontainers.image.description="Rocky Linux Desktop in the browser with a per-install login" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["--wait"]
