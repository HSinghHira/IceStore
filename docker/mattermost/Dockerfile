# syntax=docker/dockerfile:1.7
#
# Mattermost, as upstream ships it, plus PostgreSQL inside and one IceStore
# start script: per-install secrets and database password, made on the first
# start and kept in /data. supervisord runs PostgreSQL and Mattermost.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM mattermost/mattermost-team-edition:12.2.1 AS img-mattermost

# Upstream's image has no shell or package manager since Mattermost 11, so the
# app is copied onto Debian, which has PostgreSQL and supervisord.
FROM debian:trixie-slim

RUN apt-get update && apt-get install -y --no-install-recommends postgresql postgresql-contrib supervisor openssl util-linux curl ca-certificates tzdata && rm -rf /var/lib/apt/lists/* \
 && groupadd -g 2000 mattermost && useradd -u 2000 -g 2000 -d /mattermost -M -s /usr/sbin/nologin mattermost
COPY --from=img-mattermost --chown=2000:2000 /mattermost /mattermost
ENV PATH=/mattermost/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    MM_SERVICESETTINGS_ENABLELOCALMODE=true \
    MM_INSTALL_TYPE=docker
WORKDIR /mattermost

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/mattermost-svc
COPY supervisord.conf /etc/icestore-supervisord.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/mattermost-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="mattermost" \
      org.opencontainers.image.description="Mattermost with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
