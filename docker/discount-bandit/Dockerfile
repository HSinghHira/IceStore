# syntax=docker/dockerfile:1.7
#
# Discount Bandit, as upstream ships it, plus one IceStore start script
# that gives every install its own Laravel APP_KEY (made on first start,
# kept next to the SQLite database), sets APP_URL/ASSET_URL from the app
# settings and the time zone from ZimaOS, then runs upstream's entrypoint
# (migrations, workers, FrankenPHP).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM cybrarist/discount-bandit:v4.0.5

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="discount-bandit" \
      org.opencontainers.image.description="Discount Bandit with a per-install APP_KEY" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["docker/entrypoint.sh"]
