# syntax=docker/dockerfile:1.7
#
# Jetlog, as upstream ships it, plus one IceStore start script:
#   - SECRET_KEY (signs sign-in tokens) is made for each install.
#   - Upstream makes the first user admin with the password "admin". The
#     line below makes it read JETLOG_ADMIN_PASSWORD instead (the start
#     script fills it in); the grep stops the build if upstream's line moves.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM pbogre/jetlog:1.2

RUN grep -q 'default_password = hash_password("admin")' /app/server/database.py \
 && sed -i 's/default_password = hash_password("admin")/default_password = hash_password(os.environ.get("JETLOG_ADMIN_PASSWORD") or "admin")/; s/print("Creating first user admin:admin...")/print("Creating first user admin (password: see the CREDENTIALS box)...")/' /app/server/database.py \
 && grep -q 'JETLOG_ADMIN_PASSWORD' /app/server/database.py \
 && grep -q '^import os' /app/server/database.py

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="jetlog" \
      org.opencontainers.image.description="Jetlog with a per-install secret key and admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials
EXPOSE 3000
ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/icestore-init"]
CMD ["/entrypoint.sh"]
