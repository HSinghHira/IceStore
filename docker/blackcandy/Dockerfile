# syntax=docker/dockerfile:1.7
#
# Black Candy, as upstream ships it, plus one IceStore start script that
#   - keeps a SECRET_KEY_BASE in /rails/storage, so sign-ins survive a restart
#     (upstream makes a new one on every start);
#   - replaces the seeded admin's well-known password (foobar) with one made
#     on first start, and prints the login in a CREDENTIALS box;
#   - hands /rails/storage to the app user, which can't write to the folder
#     ZimaOS makes.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/blackcandy-org/blackcandy:3.2.2

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="blackcandy" \
      org.opencontainers.image.description="Black Candy with a per-install admin password and a kept secret key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /rails
ENTRYPOINT ["/usr/local/bin/icestore-init", "./bin/docker-entrypoint"]
CMD ["./bin/thrust", "./bin/rails", "server"]
