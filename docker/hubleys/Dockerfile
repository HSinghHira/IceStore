# syntax=docker/dockerfile:1.7
#
# Hubleys, as upstream ships it, with one change so it works on a plain
# http address without setting ORIGIN by hand:
#
#   SvelteKit's node server works out the page's own address from the
#   request when ORIGIN is unset, but guesses https when no proxy header
#   says otherwise. Then every settings form is refused as a cross-site
#   POST on http://<ZimaOS IP>:<port>. The sed below makes the guess http,
#   and PROTOCOL_HEADER still lets an HTTPS reverse proxy say https.
#
# It also runs as root, so it can write the root-owned /data folder ZimaOS
# makes, and turns on single-user mode (no reverse-proxy sign-in needed).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/knrdl/hubleys-dashboard:0.7.1

USER 0:0
RUN set -e; f=$(grep -l "|| 'https'" /app/server/chunks/handler-*.js | head -1); \
    [ -n "$f" ] || { echo "SvelteKit handler not found"; exit 1; }; \
    sed -i "s/normalise_header(protocol_header, headers\[protocol_header\]) || 'https'/normalise_header(protocol_header, headers[protocol_header]) || 'http'/" "$f"; \
    grep -q "|| 'http'$" "$f" || grep -q "|| 'http'" "$f"

ENV SINGLE_USER_MODE=true \
    PROTOCOL_HEADER=x-forwarded-proto

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="hubleys" \
      org.opencontainers.image.description="Hubleys dashboard that works on a plain http address in single-user mode" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["node", "/app/entrypoint.js"]
