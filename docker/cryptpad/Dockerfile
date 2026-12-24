# syntax=docker/dockerfile:1.7
#
# CryptPad, as upstream ships it, plus one IceStore start script that works
# out the sandbox address (CPAD_SANDBOX_DOMAIN) from the main address when it
# is left blank: the same host on port 7608, the second published port. So
# people only type their ZimaOS IP once.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM cryptpad/cryptpad:version-2026.10.2

USER root
COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="cryptpad" \
      org.opencontainers.image.description="CryptPad with the sandbox address worked out from the main one" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["npm", "start"]
