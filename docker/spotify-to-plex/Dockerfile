# syntax=docker/dockerfile:1.7
#
# Spotify to Plex, as upstream ships it, plus one IceStore start script that
# makes this install's own secrets on first start (docker/spotify-to-plex/icestore-init.sh).
# The daily bumper (update-upstream.yml) moves the tag below.

FROM jjdenhertog/spotify-to-plex:1.0.116

# --chmod, not a RUN chmod: the upstream image may run as a non-root user.
COPY --chmod=755 icestore-init.sh /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="spotify-to-plex" \
      org.opencontainers.image.description="Spotify to Plex with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["supervisord", "-n", "-c", "/etc/supervisor/conf.d/supervisord.conf"]
