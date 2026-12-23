# syntax=docker/dockerfile:1.7
#
# Raneto, as upstream ships it, plus:
#   - the editor login read from the environment: upstream's config.js has
#     admin / password written in it. The start script makes a password per
#     install (RANETO_ADMIN_PASSWORD) and shows it in the CREDENTIALS box;
#   - content/ (the Markdown pages) is its own volume, filled with
#     upstream's example pages on the first start. It cannot be a symlink:
#     Raneto refuses files whose real path is outside content/;
#   - a per-install SESSION_SECRET;
#   - working over plain http at an IP address: upstream's CSP has
#     upgrade-insecure-requests (browsers then load the CSS and scripts over
#     https and the page shows unstyled) and its session cookie is Secure
#     whenever NODE_ENV is production (sign-in never sticks). Both now follow
#     SESSION_COOKIE_SECURE (default false); sessions live in /data/sessions.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM raneto/raneto:0.18.1

USER root
RUN apk add --no-cache setpriv openssl
WORKDIR /opt/raneto
RUN set -eux; \
    cp -a content /opt/raneto-content.dist; \
    node -e ' \
      const fs = require("fs"); const f = "config/config.js"; let s = fs.readFileSync(f, "utf8"); \
      const re = /credentials: \[[\s\S]*?\n  \],/; \
      if (!re.test(s)) { console.error("credentials block not found"); process.exit(1); } \
      s = s.replace(re, "credentials: [\n    {\n      username: process.env.RANETO_ADMIN_USER || \"admin\",\n      password: process.env.RANETO_ADMIN_PASSWORD,\n    },\n  ],"); \
      fs.writeFileSync(f, s);'; \
    grep -q 'RANETO_ADMIN_PASSWORD' config/config.js; \
    f=app/index.js; \
    grep -q "upgradeInsecureRequests: \[\]," "$f"; \
    grep -q "secure: process.env.NODE_ENV === 'production'," "$f"; \
    sed -i -e "s/upgradeInsecureRequests: \[\],/upgradeInsecureRequests: process.env.SESSION_COOKIE_SECURE === 'true' ? [] : null,/" \
      -e "s/secure: process.env.NODE_ENV === 'production',/secure: process.env.SESSION_COOKIE_SECURE === 'true',/" "$f"; \
    grep -q "SESSION_COOKIE_SECURE === 'true' ? \[\] : null" "$f"; \
    rm -rf sessions; ln -s /data/sessions sessions
COPY icestore-start.sh /usr/local/bin/icestore-start
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-start /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="raneto" \
      org.opencontainers.image.description="Raneto with its pages in /data and a per-install editor password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
VOLUME ["/data", "/opt/raneto/content"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=20s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-start"]
CMD ["node","server.js"]
