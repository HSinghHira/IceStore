# syntax=docker/dockerfile:1.7
#
# Grafana, as upstream ships it, plus one IceStore start script that makes a
# per-install admin password on first start (kept in the data folder), hands
# it to Grafana as GF_SECURITY_ADMIN_PASSWORD and prints it in a CREDENTIALS
# box. Then upstream's /run.sh runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM grafana/grafana:13.4.1

USER root
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="grafana" \
      org.opencontainers.image.description="Grafana with a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
