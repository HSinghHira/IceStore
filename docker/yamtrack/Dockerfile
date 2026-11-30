# syntax=docker/dockerfile:1.7
#
# Yamtrack, as upstream ships it (nginx + gunicorn + celery under
# supervisord), plus the Redis it needs as one more supervisord program, and
# one IceStore start script that gives every install its own SECRET (upstream
# falls back to a fixed key), kept in the db folder.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/fuzzygrim/yamtrack:0.26.3

RUN apk add --no-cache redis \
 && printf '\n[program:redis]\ncommand=redis-server --bind 127.0.0.1 --port 6379 --save "" --appendonly no --protected-mode yes\nuser=redis\npriority=0\nstdout_logfile=/dev/stdout\nstdout_logfile_maxbytes=0\nstderr_logfile=/dev/stderr\nstderr_logfile_maxbytes=0\n' >> /etc/supervisord.conf

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="yamtrack" \
      org.opencontainers.image.description="Yamtrack with built-in Redis and a per-install secret" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/entrypoint.sh"]
