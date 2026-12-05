# syntax=docker/dockerfile:1.7
#
# TimeTagger, as upstream ships it, plus one IceStore start script that makes
# a login (user admin, a password made for this install, stored bcrypt-hashed
# in TIMETAGGER_CREDENTIALS) on the first start. Upstream's example ships the
# login test:test. The password is shown in the CREDENTIALS banner.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/almarklein/timetagger:v26.1.3

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

ENV TIMETAGGER_BIND=0.0.0.0:80 \
    TIMETAGGER_DATADIR=/root/_timetagger

LABEL org.opencontainers.image.title="timetagger" \
      org.opencontainers.image.description="TimeTagger with a per-install login" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["python", "-m", "timetagger"]
