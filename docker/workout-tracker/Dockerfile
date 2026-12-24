# syntax=docker/dockerfile:1.7
#
# Workout Tracker, as upstream ships it (Alpine), plus one IceStore start
# script that gives every install its own JWT encryption key (made on first
# start, kept in /data), so sign-ins survive a restart or an update.
# Upstream makes a new random key on every start when none is set.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/jovandeginste/workout-tracker:3.1.0

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

# In the image too, so `docker exec` commands read the same key.
ENV WT_JWT_ENCRYPTION_KEY_FILE=/data/.jwt_encryption_key

LABEL org.opencontainers.image.title="workout-tracker" \
      org.opencontainers.image.description="Workout Tracker with a per-install JWT encryption key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/app/workout-tracker"]
