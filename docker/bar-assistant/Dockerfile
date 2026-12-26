# syntax=docker/dockerfile:1.7
#
# Bar Assistant in one container: upstream's API image (serversideup PHP,
# nginx and s6) plus
#   - Salt Rim, the web app, copied from its own image and served by an
#     IceStore gateway server on 8080 (the API's nginx moves to 8081);
#   - Meilisearch, copied whole from its Alpine image into /opt/meili and run
#     by s6 with its own musl loader;
#   - one start script that makes the app key and Meilisearch master key on
#     first start and keeps everything in /data.
#
# The daily bumper (update-upstream.yml) moves the tags below.

FROM barassistant/salt-rim:5.15.1 AS img-saltrim
# auto-update: keep-major (Bar Assistant pins the Meilisearch line it supports)
FROM getmeili/meilisearch:v1.60.2 AS img-meili

FROM barassistant/server:6.17.1

USER root
COPY --from=img-saltrim /var/www/html /opt/salt-rim
COPY --from=img-saltrim /var/www/config.js /opt/salt-rim.config.tpl
COPY --from=img-meili / /opt/meili/
RUN set -eux; \
    f=config/filesystems.php; \
    grep -q "env('APP_URL') . '/uploads'" "$f"; \
    sed -i "s|env('APP_URL') . '/uploads'|env('ICESTORE_PUBLIC_PATH', '/bar') . '/uploads'|; s|env('APP_URL') . '/catalog'|env('ICESTORE_PUBLIC_PATH', '/bar') . '/catalog'|" "$f"; \
    grep -q ICESTORE_PUBLIC_PATH "$f"; \
    # The browser queries Meilisearch itself at the search_host the API
    # returns: give it /search on the address the browser used, not the
    # internal 127.0.0.1:7700 the API talks to.
    pub="((request()->header('X-Forwarded-Proto') ?: request()->getScheme()) . '://' . request()->getHttpHost() . '/search')"; \
    for f in app/Http/Controllers/ServerController.php app/Http/Resources/BarResource.php; do \
      grep -q "config('scout.meilisearch.host')" "$f"; \
      sed -i "s|config('scout.meilisearch.host')|$pub|" "$f"; \
      grep -q "getHttpHost() . '/search'" "$f"; \
    done; \
    /opt/meili/lib/ld-musl-*.so.1 --library-path /opt/meili/usr/lib:/opt/meili/lib /opt/meili/bin/meilisearch --version

COPY gateway.conf /etc/nginx/conf.d/icestore-gateway.conf
COPY s6/meilisearch /etc/s6-overlay/s6-rc.d/meilisearch
COPY s6/icestore-perms /etc/s6-overlay/s6-rc.d/icestore-perms
COPY perms.sh /etc/s6-overlay/scripts/icestore-perms
RUN chmod +x /etc/s6-overlay/s6-rc.d/meilisearch/run /etc/s6-overlay/scripts/icestore-perms; \
    touch /etc/s6-overlay/user-bundles.d/user/contents.d/meilisearch \
          /etc/s6-overlay/user-bundles.d/user/contents.d/icestore-perms \
          /etc/s6-overlay/s6-rc.d/99-bass/dependencies.d/meilisearch \
          /etc/s6-overlay/s6-rc.d/php-fpm/dependencies.d/icestore-perms

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

ENV NGINX_HTTP_PORT=8081 \
    NGINX_LISTEN_IP_PROTOCOL=ipv4 \
    HEALTHCHECK_PATH=/healthcheck \
    CACHE_DRIVER=file \
    SESSION_DRIVER=file \
    MEILISEARCH_HOST=http://127.0.0.1:7700

LABEL org.opencontainers.image.title="bar-assistant" \
      org.opencontainers.image.description="Bar Assistant API, Salt Rim and Meilisearch in one container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/bar/api/server/version || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/init"]
