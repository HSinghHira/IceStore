# syntax=docker/dockerfile:1.7
#
# QuizDock's own all-in-one image (:standalone: the app, PostgreSQL and
# Redis), plus one IceStore start script that:
#   - gives the /data folder ZimaOS makes (owned by root) to the image's
#     quizdock user, so PostgreSQL can start there;
#   - makes an ADMIN_TOKEN for this install (local mode has no accounts, so
#     the web administration and the setup wizard ask for it) and shows it
#     in the CREDENTIALS box;
#   - then runs upstream's start script as quizdock.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM fchaussin/quizdock:standalone-0.23.0

USER root
RUN apt-get update \
 && apt-get install -y --no-install-recommends openssl util-linux curl \
 && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="quizdock" \
      org.opencontainers.image.description="QuizDock (app, PostgreSQL and Redis) with a per-install admin token" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/icestore-init"]
CMD ["/usr/local/bin/start.sh"]
