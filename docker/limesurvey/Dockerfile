# syntax=docker/dockerfile:1.7
#
# LimeSurvey, as upstream ships it, plus MariaDB inside and one IceStore
# start script: per-install secrets and database password, made on the first
# start and kept in /data. supervisord runs MariaDB and LimeSurvey.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM martialblog/limesurvey:7.15.1-261217-apache

USER root
RUN apt-get update && apt-get install -y --no-install-recommends mariadb-server mariadb-client supervisor openssl util-linux curl ca-certificates tzdata && rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/limesurvey-svc
COPY supervisord.conf /etc/icestore-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/limesurvey-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="limesurvey" \
      org.opencontainers.image.description="LimeSurvey with MariaDB inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
