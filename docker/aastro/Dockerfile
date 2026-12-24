# Aastro for IceStore: upstream's image plus a start script.
#
# Aastro will not start without a YAML config file, and the image ships
# none. The start script writes a small working starter config to
# /data/aastro.yaml on first start (one example route and the admin port
# opened inside the container), then runs Aastro with it. Edit that file
# in the Files app and restart the app to add your own routes.
FROM capricont/aastro:0.14.0

USER root
COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AASTRO_CONFIG=/data/aastro.yaml

EXPOSE 7805 9090
HEALTHCHECK --interval=30s --timeout=10s --start-period=20s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:9090/__health || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
