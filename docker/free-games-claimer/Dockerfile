# syntax=docker/dockerfile:1.7
#
# free-games-claimer-remaster, as upstream ships it, plus:
#   - icestore-init: per-install passwords for the setup page and noVNC, the
#     CREDENTIALS banner, and the [ZIMAOS-IP-ADDRESS] placeholder in VNC_URL
#     turned into a working default.
#   - dashboard.py (plain Python, no packages) on port 7080: one password,
#     then store sign-ins with each store's logo (logos/, see SOURCES.md),
#     the browser view (upstream's noVNC, moved to 7081 inside and reached
#     through the page), schedule, notifications, claimed games and the log.
#     Settings saved there win over the app settings.
#   - icestore-run, the command: keeps the page up and starts the bot with
#     the page's settings, again whenever they change.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/p-adamiec/free-games-claimer-remaster:v1.18

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY icestore-run.sh /usr/local/bin/icestore-run
COPY dashboard.py /usr/local/lib/icestore/
COPY logos/ /usr/local/lib/icestore/logos/
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/icestore-run /usr/local/lib/icestore/credentials.sh \
 && chmod -R a+rX /usr/local/lib/icestore \
 && python3 -m py_compile /usr/local/lib/icestore/dashboard.py \
 && python3 -c "import apprise, sqlite3" \
 && command -v setsid && command -v pkill \
 && test -f /fgc/main.py \
 && grep -q 'to finish manually (waiting' /fgc/src/core/claimer.py \
 && grep -q 'Starting claiming run' /fgc/main.py \
 && grep -q 'Claiming run complete' /fgc/main.py

# The page reads these lines from upstream's log (checked above, so a
# renamed line fails the build instead of the page going quiet).

# Set in the image so the bot's own screen checks (display.py) and a
# `docker exec` see noVNC on its new port.
ENV NOVNC_PORT=7081

HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=3 \
    CMD curl -fsS -o /dev/null http://127.0.0.1:7080/healthz || exit 1

LABEL org.opencontainers.image.title="free-games-claimer" \
      org.opencontainers.image.description="free-games-claimer-remaster with a password-protected setup page" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/local/bin/icestore-run"]
