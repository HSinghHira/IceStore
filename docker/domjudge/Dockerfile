# syntax=docker/dockerfile:1.7
#
# DOMjudge domserver, as upstream ships it, plus:
#   - MariaDB (Ubuntu's package), so the database upstream runs as a second
#     container lives in the same one: started for upstream's setup scripts,
#     then run by upstream's supervisord;
#   - DOMjudge's generated secrets (admin, judgehost and Symfony) kept in
#     /data/etc, so they survive updates;
#   - the judgehost password written to /data/judgehost/password for the
#     judgehost container next to it (JUDGEDAEMON_PASSWORD_FILE);
#   - one IceStore start script that makes the database passwords for this
#     install (upstream's image ships "domjudge" for both).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM domjudge/domserver:9.0.3

USER 0:0
RUN apt-get update \
 && apt-get install -y --no-install-recommends mariadb-server openssl \
 && rm -rf /var/lib/apt/lists/* \
 && cd /opt/domjudge/domserver/etc \
 && for f in restapi.secret symfony_app.secret initial_admin_password.secret; do ln -s "/data/etc/$f" "$f"; done

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY 40-icestore-mariadb.sh /scripts/start.d/40-icestore-mariadb.sh
COPY 95-icestore-mariadb-stop.sh /scripts/start.d/95-icestore-mariadb-stop.sh
COPY 90-icestore-judgehost.sh /scripts/post-start.d/90-icestore-judgehost.sh
COPY mariadb.conf /etc/supervisor/conf.d/mariadb.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh \
      /scripts/start.d/40-icestore-mariadb.sh /scripts/start.d/95-icestore-mariadb-stop.sh \
      /scripts/post-start.d/90-icestore-judgehost.sh

LABEL org.opencontainers.image.title="domjudge" \
      org.opencontainers.image.description="DOMjudge domserver with MariaDB and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/scripts/start.sh"]
