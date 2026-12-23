FROM portabase/portabase:1.39.2

LABEL org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"
LABEL org.opencontainers.image.description="Portabase for IceStore: a secret key and database password made for each install"

COPY --from=common lib.sh /usr/local/lib/icestore/lib.sh
COPY icestore-start.sh /usr/local/bin/icestore-start

# A spot in nginx's one server block for the note shown while PROJECT_URL
# still has the [ZIMAOS-IP-ADDRESS] placeholder (see icestore-start.sh).
RUN chmod 755 /usr/local/bin/icestore-start \
 && grep -q '^        listen 80;' /etc/nginx/nginx.conf \
 && sed -i 's|^        listen 80;|        listen 80;\n        include /etc/nginx/icestore-guard.conf;|' /etc/nginx/nginx.conf \
 && : > /etc/nginx/icestore-guard.conf \
 && nginx -t

ENTRYPOINT ["/usr/local/bin/icestore-start"]
