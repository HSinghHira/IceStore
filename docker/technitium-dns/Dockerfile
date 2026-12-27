# syntax=docker/dockerfile:1.7
#
# Technitium DNS Server, as upstream ships it, plus one IceStore start script
# that gives every install its own admin password (made on first start, kept
# in /etc/dns) instead of upstream's default admin / admin, and prints the
# login in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM technitium/dns-server:15.6.2

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="technitium-dns" \
      org.opencontainers.image.description="Technitium DNS Server with a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /opt/technitium/dns
ENTRYPOINT ["/usr/local/bin/icestore-init", "/usr/bin/dotnet", "/opt/technitium/dns/DnsServerApp.dll"]
CMD ["/etc/dns"]
