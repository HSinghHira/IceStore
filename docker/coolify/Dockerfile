# syntax=docker/dockerfile:1.7
#
# Coolify, as upstream ships it, plus everything its host installer sets up
# next to it, so the whole thing is one ZimaOS app:
#   - PostgreSQL 18 and Redis (Alpine packages) instead of the coolify-db and
#     coolify-redis containers;
#   - its own Docker engine (Docker in Docker). Coolify builds and runs your
#     apps, its Traefik proxy and its helper containers there, so it never
#     touches the ZimaOS Docker and the /data/coolify paths it hands to
#     Docker are the same inside and out;
#   - an SSH server on 127.0.0.1 only: Coolify manages "localhost" over SSH
#     as root@host.docker.internal, which here is this container;
#   - one IceStore start script (icestore-init.sh) that makes every install's
#     own keys and passwords, starts the services above with supervisord and
#     then hands over to upstream's own entrypoint and s6 (still PID 1, still
#     as www-data, exactly as upstream runs it).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM coollabsio/coolify:4.7.12

USER root

# PostgreSQL 18 is the major upstream's upgrade script moves installs to (the
# image already ships its client). docker-cli-compose / buildx: Coolify runs
# `docker compose` and `docker buildx` over SSH on the server.
# Redis, or Valkey with its redis-* names where Alpine has dropped Redis.
RUN set -eux; \
    apk add --no-cache \
      bash openssl tzdata supervisor setpriv \
      postgresql18 postgresql18-contrib \
      docker docker-cli-compose docker-cli-buildx \
      iptables ip6tables e2fsprogs xz pigz \
      openssh-server openssh-keygen; \
    apk add --no-cache redis || apk add --no-cache valkey valkey-compat; \
    command -v redis-server && command -v redis-cli; \
    id redis || { addgroup -S redis; adduser -S -D -H -G redis redis; }; \
    test -x /usr/libexec/postgresql18/postgres

# Realtime and terminal WebSockets: upstream's nginx already proxies /app/ and
# /terminal/ws on 8080. Make the browser use the port it is on (7257, or none
# behind a reverse proxy) instead of the 6001 / 6002 ports the host installer
# publishes. Both edits fail the build if upstream changes those lines.
RUN set -eux; \
    f=/var/www/html/bootstrap/helpers/shared.php; \
    grep -q "return '6001';" "$f"; \
    sed -i "s|return '6001';|return (string) \$port;|" "$f"; \
    t=/var/www/html/resources/views/livewire/project/shared/terminal.blade.php; \
    grep -q 'port: "{{ config(.constants.terminal.port.) }}"' "$t"; \
    sed -i 's|port: "{{ config(.constants.terminal.port.) }}"|port: "{{ config('"'"'constants.terminal.port'"'"') }}" \|\| window.location.port|' "$t"; \
    grep -q 'window.location.port' "$t"

# Coolify's storage folders live in /data/coolify, as the host installer
# mounts them; .env is the one in /data/coolify/source, like upstream.
RUN set -eux; \
    cd /var/www/html/storage/app; \
    for d in ssh applications databases services backups images; do \
      rm -rf "$d"; ln -s "/data/coolify/$d" "$d"; \
    done; \
    ln -sf /data/coolify/source/.env /var/www/html/.env

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/coolify-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# s6 runs this when the container stops: it stops supervisord (Docker,
# PostgreSQL, Redis) cleanly before s6 exits.
COPY cont-finish.sh /etc/cont-finish.d/99-icestore-stop
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/coolify-svc \
      /etc/cont-finish.d/99-icestore-stop /usr/local/lib/icestore/credentials.sh

# Set here, not only in the start script, so `docker exec` sees them too.
# The finish scripts may take up to 80 s (Docker stops your apps first).
ENV DB_HOST=127.0.0.1 \
    REDIS_HOST=127.0.0.1 \
    AUTOUPDATE=false \
    S6_KILL_FINISH_MAXTIME=80000 \
    S6_SERVICES_GRACETIME=10000 \
    AIO_CRED_FILE=/tmp/icestore-credentials

LABEL org.opencontainers.image.title="coolify" \
      org.opencontainers.image.description="Coolify with PostgreSQL, Redis and its own Docker engine inside, for ZimaOS" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080 80 443
HEALTHCHECK --interval=30s --timeout=5s --start-period=300s --retries=5 \
  CMD curl -fs -o /dev/null http://127.0.0.1:8080/api/health && timeout 10 docker info >/dev/null 2>&1 || exit 1

# The start script runs as root and ends with
#   exec setpriv (www-data) docker-php-serversideup-entrypoint /init
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/init"]
