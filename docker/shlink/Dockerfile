# syntax=docker/dockerfile:1.7
#
# Shlink and its web client in one container:
#   - Shlink (short links and the REST API) as upstream runs it, on 8090
#     behind nginx on 8080, with SQLite in /etc/shlink/data;
#   - shlink-web-client (static files) on 8081, served by nginx, already
#     connected to this Shlink with a per-install API key;
#   - a start script that makes that key (INITIAL_API_KEY) and the short
#     link domain from PUBLIC_URL. The bare short link address opens the
#     web app.
#
# The daily bumper (update-upstream.yml) moves the tags below.

FROM shlinkio/shlink-web-client:4.9.1 AS img-web

FROM shlinkio/shlink:5.2.1

USER root
RUN apk add --no-cache nginx setpriv openssl
# Shlink builds short links from the host of DEFAULT_DOMAIN and drops its
# port, so "192.168.1.5:7435" gave http://192.168.1.5/abc. Keep the port.
RUN f=/etc/shlink/module/Core/src/ShortUrl/Helper/ShortUrlStringifier.php; \
    sed -i -e 's/\[\$host, \$path\] = (static/[$host, $path, $port] = (static/' \
      -e "s/return \['', ''\];/return ['', '', null];/" \
      -e 's/return \[\$tempUri->getHost(), \$tempUri->getPath()\];/return [$tempUri->getHost(), $tempUri->getPath(), $tempUri->getPort()];/' \
      -e 's/->withHost(\$host)$/->withHost($host)->withPort($port)/' "$f"; \
    grep -q 'withPort(\$port)' "$f"; grep -q 'getPort()\]' "$f"; grep -q "'', '', null" "$f"
COPY --from=img-web /usr/share/nginx/html /opt/shlink-web
RUN rm -f /opt/shlink-web/servers.json
COPY nginx-web.conf /etc/nginx/http.d/default.conf
RUN touch /etc/nginx/shlink-root.conf
COPY icestore-start.sh /usr/local/bin/icestore-start
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-start /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="shlink" \
      org.opencontainers.image.description="Shlink with its web client and a per-install API key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080 8081
VOLUME /etc/shlink/data
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:8090/rest/health && wget -q -O /dev/null http://127.0.0.1:8081/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-start"]
CMD ["/bin/sh","./docker-entrypoint.sh"]
