# Portkey for IceStore: upstream's image plus a start script.
#
# Upstream reads one config.yml. A config file can't be mounted on its own
# (a missing host file becomes an empty folder), so the config lives in the
# data folder: the start script copies a starter config.yml there on first
# start, fixes ownership and runs portkey as upstream's nonroot user.
FROM codehat/portkey:v4.0.1

USER root
RUN apk add --no-cache su-exec
COPY config.yml /usr/share/portkey/config.yml
COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["--config-path=/data/"]
