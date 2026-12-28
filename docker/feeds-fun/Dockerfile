# syntax=docker/dockerfile:1.7
#
# Feeds Fun, as upstream ships it, plus:
#   - PostgreSQL 17 (Debian's package) and supervisord, so the database
#     upstream runs as a second container lives in the same one;
#   - the web app, built from upstream's frontend-data image and served
#     by nginx on 8080 with /spa/api/ sent to the backend on 8000;
#   - upstream's single-user tag_processors.toml (AI tag prompts);
#   - one IceStore start script that runs the web app (nginx), PostgreSQL and the feed workers inside, in upstream's single-user mode, with a settings key and a database password made on the first start and kept in /data.
#
# The daily bumper (update-upstream.yml) moves the tag below.

# The web app: upstream's frontend-data image builds it when it starts;
# here it is built once, at image build time.
FROM tiendil/feeds-fun-frontend-data:1.30.0 AS img-frontend
RUN npm run build-only --prefix ./node_modules/feeds-fun \
 && mkdir -p /ffun-static-data \
 && cp -r ./node_modules/feeds-fun/dist/* /ffun-static-data/

FROM tiendil/feeds-fun-backend:1.30.0

USER 0:0
RUN mkdir -p /etc/postgresql-common/createcluster.d \
 && echo "create_main_cluster = false" > /etc/postgresql-common/createcluster.d/icestore.conf \
 && apt-get update \
 && apt-get install -y --no-install-recommends postgresql-17 supervisor util-linux openssl tzdata curl bash ca-certificates nginx \
 && rm -rf /var/lib/apt/lists/*
COPY --from=img-frontend /ffun-static-data/ /usr/share/feeds-fun-web/
COPY nginx.conf /etc/nginx/feeds-fun.conf
COPY tag_processors.toml /ffun/tag_processors.toml

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/feeds-fun-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/feeds-fun-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="feeds-fun" \
      org.opencontainers.image.description="Feeds Fun with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
