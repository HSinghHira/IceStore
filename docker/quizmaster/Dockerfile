# syntax=docker/dockerfile:1.7
#
# Quizmaster, as upstream ships it, plus one IceStore start script:
#   - /app/conf/quiz is the data folder; the first start copies upstream's
#     demo quiz into it, so the app works before you write your own.
#   - Play's secret key is "default-secret" in upstream's application.conf;
#     the script makes one per install and keeps it in the data folder,
#     and replaces the demo quiz's master password ("quiz") with a made one.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM nymanjens/quizmaster:v1.164

RUN cp -a /app/conf/quiz /opt/quiz-demo
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="quizmaster" \
      org.opencontainers.image.description="Quizmaster with a per-install secret and the demo quiz on the first start" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /app
ENTRYPOINT ["/__cacert_entrypoint.sh", "/usr/local/bin/icestore-init"]
CMD ["bin/server"]
