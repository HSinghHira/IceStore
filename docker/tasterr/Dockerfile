# syntax=docker/dockerfile:1.7
#
# Tasterr, as upstream ships it, plus one IceStore start script that:
#   - gives every install its own TASTERR_SECRET_KEY (made on first start,
#     kept in /data/secrets.env), which encrypts linked Plex tokens, Seerr
#     cookies and Trakt tokens;
#   - drops settings left empty in ZimaOS (several, like PLEX_SERVER_ID,
#     stop Tasterr from starting when they are set but empty);
#   - gives the app user the folder ZimaOS makes, then runs Tasterr as it.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/zacharyarthur/tasterr:2.4.0

USER root
COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="tasterr" \
      org.opencontainers.image.description="Tasterr with a per-install secret key" \
      org.opencontainers.image.licenses="AGPL-3.0-only" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["python", "-m", "tasterr"]
