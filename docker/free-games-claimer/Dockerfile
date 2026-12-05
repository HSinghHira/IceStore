# syntax=docker/dockerfile:1.7
#
# free-games-claimer-remaster, as upstream ships it, plus one IceStore start
# script that gives every install its own noVNC password (upstream leaves the
# browser view open to anyone when VNC_PASSWORD is empty) and turns the
# [ZIMAOS-IP-ADDRESS] placeholder in VNC_URL into a working default. The
# password is shown in the CREDENTIALS banner.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/p-adamiec/free-games-claimer-remaster:v1.18

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="free-games-claimer" \
      org.opencontainers.image.description="free-games-claimer-remaster with a per-install noVNC password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["python3", "main.py"]
