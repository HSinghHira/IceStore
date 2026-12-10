# syntax=docker/dockerfile:1.7
#
# KyYard, as upstream ships it, plus one IceStore start script that:
#   - drops blank settings (ZimaOS passes settings left empty as empty
#     strings; a blank KY_ADMIN_PASSWORD stops KyYard);
#   - keeps KyYard starting while KY_APP_URL is still the example or plain
#     http on a LAN address (KyYard refuses http outside localhost), and says
#     in the log to set the https address of a reverse proxy;
#   - prints the first admin password in the CREDENTIALS banner.
# KyYard makes and keeps its own session and encryption keys in /data.
# Upstream's image is distroless (no shell) and amd64 only, so a static
# busybox is added for the script.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/busnes-app/kyyard:0.6.1.5

USER 0:0
COPY --from=busybox:1.38.0-musl /bin/busybox /bin/busybox
RUN ["/bin/busybox", "--install", "-s", "/bin"]

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

# Upstream compose's settings: SQLite in /data, the image listening on all
# addresses inside its container, local capsules in /data/backups.
ENV KY_PORT=9273 \
    KY_HOST=0.0.0.0 \
    KY_ALLOW_PLAINTEXT_BIND=true \
    KY_APP_NAME=KyYard \
    KY_DB_DRIVER=sqlite \
    KY_DATA_DIR=/data \
    KY_BACKUP_DIR=/data/backups

LABEL org.opencontainers.image.title="kyyard" \
      org.opencontainers.image.description="KyYard for IceStore" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

# Runs as root; upstream's entrypoint then hands /data and the Docker socket's
# group to its kyyard user and starts the server as that user.
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
