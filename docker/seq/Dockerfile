# syntax=docker/dockerfile:1.7
#
# Seq, as upstream ships it, plus one IceStore start script that gives
# every install its own login (made on first start, kept in the data folder)
# and prints it in a CREDENTIALS box. Then upstream's own start runs.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM datalust/seq:2026.2.17959

# Installing from IceStore means accepting Seq's EULA (the tips say so).
ENV ACCEPT_EULA=Y

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="seq" \
      org.opencontainers.image.description="Seq with a per-install login" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
