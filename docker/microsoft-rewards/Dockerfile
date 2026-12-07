# syntax=docker/dockerfile:1.7
#
# Microsoft-Rewards-Script, as upstream ships it, plus Apprise for
# notifications, an IceStore start script and a small dashboard
# (dashboard.mjs, plain Node, no packages) on port 8080: sign in with one
# password (made per install, shown in the CREDENTIALS banner), then six
# steps: accounts, sign-in (codes and approvals answered on the page),
# points, settings, notifications and the log. accounts-env.cjs hands the
# accounts and settings saved on the page to every run.
# Upstream's Control API runs on 127.0.0.1 only, with a per-install token
# that only the dashboard uses, so nobody has to handle tokens.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/thenetsky/microsoft-rewards-script:5.0.0

# Apprise sends the page's notifications (Discord, Telegram, ntfy, email and
# 100+ more). Its own Python venv, so the Debian Python stays untouched.
RUN apt-get update \
 && apt-get install -y --no-install-recommends python3 python3-venv \
 && python3 -m venv /opt/apprise \
 && /opt/apprise/bin/pip install --no-cache-dir apprise \
 && ln -s /opt/apprise/bin/apprise /usr/local/bin/apprise \
 && apprise --version | head -n1 \
 && apt-get clean && rm -rf /var/lib/apt/lists/* /root/.cache

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY icestore-healthcheck.sh /usr/local/bin/icestore-healthcheck
COPY dashboard.mjs accounts-env.cjs login-bridge.cjs /usr/local/lib/icestore/
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/icestore-healthcheck \
             /usr/local/lib/icestore/credentials.sh

# Set in the image so `docker exec` (the healthcheck) sees it too.
ENV API_MODE=true \
    API_HOST=127.0.0.1 \
    API_PORT=3010

EXPOSE 8080

# Every run starts at dist/index.js (CommonJS): Run now on the page, the
# daily cron run and cluster workers. Load the accounts saved on the page
# first, after "use strict" when tsc wrote it so strict mode stays on. The
# last check fails the build if upstream moves the entry.
RUN f=/usr/src/microsoft-rewards-script/dist/index.js \
 && test -f "$f" \
 && line='require("/usr/local/lib/icestore/accounts-env.cjs");' \
 && if head -n1 "$f" | grep -q '^"use strict";'; then sed -i "1a $line" "$f"; else sed -i "1i $line" "$f"; fi \
 && grep -q 'accounts-env.cjs' "$f"

# login-bridge.cjs patches upstream's sign-in code as it loads. Fail the build
# if any function it patches was renamed or removed upstream.
COPY login-bridge-check.cjs /tmp/login-bridge-check.cjs
RUN node /tmp/login-bridge-check.cjs && rm /tmp/login-bridge-check.cjs

# Upstream's healthcheck needs the token, which only the start script knows.
HEALTHCHECK --interval=60s --timeout=5s --start-period=60s --retries=3 \
    CMD ["/usr/local/bin/icestore-healthcheck"]

LABEL org.opencontainers.image.title="microsoft-rewards" \
      org.opencontainers.image.description="Microsoft-Rewards-Script with a simple password-protected dashboard" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/icestore-init"]
