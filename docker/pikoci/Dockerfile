# PikoCI for IceStore: upstream's image plus a start script.
#
# The server needs a JWT secret and seeds a default admin/admin123 login,
# so the start script makes this install's own JWT secret and admin
# password on first start (kept in /data/.icestore-secrets), hashes the
# password with `pikoci user-password` and hands it to the server with
# --users (upstream only applies it while admin still has the default
# password). Data lives in a SQLite file in /data.
FROM ghcr.io/pikoci/pikoci:v0.8.0

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="pikoci" \
      org.opencontainers.image.description="PikoCI with a per-install JWT secret and admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/health || exit 1

# tini stays PID 1, as upstream has it (it reaps git/curl helpers).
ENTRYPOINT ["/sbin/tini", "--", "/usr/local/bin/icestore-init"]
CMD ["server"]
