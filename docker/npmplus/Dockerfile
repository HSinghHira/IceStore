# syntax=docker/dockerfile:1.7
#
# NPMplus, as upstream ships it, plus one IceStore start script that makes
# a cookie secret once per install (kept in /data/.icestore-cookie-secret)
# and hands it over with upstream's COOKIE_SECRET_FILE. Without it NPMplus
# makes a new secret on every start, which signs everyone out of the admin
# page and ends every API token whenever the app restarts.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM zoeyvid/npmplus:449

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="npmplus" \
      org.opencontainers.image.description="NPMplus with a per-install cookie secret" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["tini", "--", "/usr/local/bin/icestore-init"]
CMD ["entrypoint.sh"]
