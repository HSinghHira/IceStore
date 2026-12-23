# syntax=docker/dockerfile:1.7
#
# Dockpeek, as upstream ships it, plus one IceStore start script that gives
# every install its own SECRET_KEY and password (made on first start, kept
# in the data folder) instead of the admin/admin in upstream's examples.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM dockpeek/dockpeek:v1.7.3

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="dockpeek" \
      org.opencontainers.image.description="Dockpeek Docker dashboard with a per-install secret key and password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["gunicorn", "-c", "gunicorn.conf.py", "run:app"]
