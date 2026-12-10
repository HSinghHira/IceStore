# syntax=docker/dockerfile:1.7
#
# OpenHabitTracker (Blazor Server), as upstream ships it, plus one IceStore
# start script. Upstream's defaults are the admin password "admin" and a
# fixed JWT secret; here both are made once per install and kept in the data
# folder.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM jinjinov/openhabittracker:1.2.7
USER root

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="openhabittracker" \
      org.opencontainers.image.description="OpenHabitTracker with a per-install admin password and JWT secret" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["dotnet", "OpenHT.dll"]
