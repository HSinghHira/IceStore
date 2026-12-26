# syntax=docker/dockerfile:1.7
#
# MacroTrackr in one container: upstream's backend image (Bun, SQLite,
# Alpine) plus
#   - the built web app from upstream's frontend image, served by Alpine's
#     nginx with upstream's own nginx rules (nginx.conf says what changed);
#   - a crypto.randomUUID stand-in, so the web app also opens over plain
#     http on your network (icestore-uuid.js);
#   - supervisord for the two, and a start script that keeps the database
#     in /data and fixes the session cookie for plain http.
#
# The daily bumper (update-upstream.yml) moves the tags below.

FROM arogan178/macrotrackr-frontend:v3.8.0 AS img-frontend

FROM arogan178/macrotrackr-backend:v3.8.0

USER root
RUN apk add --no-cache nginx supervisor tzdata sed

COPY --from=img-frontend /usr/share/nginx/html /usr/share/nginx/html
# crypto.randomUUID for plain-http pages (icestore-uuid.js says why), loaded
# first in every page that has a <head>. The .html.gz copies nginx would
# serve instead are made again from the changed pages.
COPY icestore-uuid.js /usr/share/nginx/html/icestore-uuid.js
RUN cd /usr/share/nginx/html \
 && find . -name '*.html' | while read -r f; do \
      grep -q '<head>' "$f" || continue; \
      grep -q 'icestore-uuid.js' "$f" || sed -i '0,/<head>/s#<head>#<head><script src="/icestore-uuid.js"></script>#' "$f"; \
      if [ -f "$f.gz" ]; then gzip -9 -k -f "$f"; fi; \
    done \
 && grep -q icestore-uuid.js index.html
COPY nginx.conf /etc/nginx/http.d/default.conf
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="macrotrackr" \
      org.opencontainers.image.description="MacroTrackr backend and web app in one container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["supervisord", "-n", "-c", "/etc/supervisor/icestore.conf"]
