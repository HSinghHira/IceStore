# syntax=docker/dockerfile:1.7
#
# MIND, as upstream ships it, plus one IceStore start script. Upstream makes
# its admin account with the password "admin" on first start. Here that
# default is read from MIND_ADMIN_PASSWORD, which the start script fills in
# with a password made once per install and kept in the data folder.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM mrcas/mind:v1.5.4

# Read the first admin password from the environment instead of "admin".
# grep first, so a changed upstream file fails the build instead of shipping
# the default password.
RUN grep -q '^    ADMIN_PASSWORD = "admin"$' /app/backend/base/definitions.py \
 && sed -i 's|^    ADMIN_PASSWORD = "admin"$|    ADMIN_PASSWORD = __import__("os").environ.get("MIND_ADMIN_PASSWORD") or "admin"|' /app/backend/base/definitions.py \
 && grep -q 'MIND_ADMIN_PASSWORD' /app/backend/base/definitions.py

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="mind" \
      org.opencontainers.image.description="MIND reminders with a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/app/entrypoint.sh", "python3", "/app/MIND.py", "--LogFolder", "/app/logs"]
