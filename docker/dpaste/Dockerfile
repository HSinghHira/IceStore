# syntax=docker/dockerfile:1.7
#
# dpaste, as upstream ships it (darrenofficial/dpaste), plus one IceStore start script
# that gives every install its own Django SECRET_KEY (made on the first start
# and kept in the data folder) and keeps the snippet database in the data
# folder.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM darrenofficial/dpaste:8efd712a

USER 0:0
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="dpaste" \
      org.opencontainers.image.description="dpaste with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/bin/sh", "-c", "./manage.py migrate --noinput && ./manage.py pyuwsgi --http=:${PORT} --logger file:/var/log/uwsgi.log"]
