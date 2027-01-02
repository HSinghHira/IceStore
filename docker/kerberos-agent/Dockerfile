# syntax=docker/dockerfile:1.7
#
# Kerberos Agent, as upstream ships it, plus one IceStore start script that gives
# every install its own login (made on first start, kept in the data folder)
# and prints it in a CREDENTIALS box. Then upstream's own start runs.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM kerberos/agent:v3.17.5

# The start script runs as root to set up the folders, then runs the agent
# as the image's agent user. A clean copy of the default config is kept for
# a new, empty config folder.
USER root
RUN cp -a /home/agent/data/config /home/agent/config.icestore

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="kerberos-agent" \
      org.opencontainers.image.description="Kerberos Agent with a per-install login" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["./main", "-action", "run"]
