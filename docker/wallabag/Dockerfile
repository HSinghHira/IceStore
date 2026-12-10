# syntax=docker/dockerfile:1.7
#
# wallabag, as upstream ships it (nginx + php-fpm under s6, SQLite), plus
# one IceStore start script:
#   - SYMFONY__ENV__SECRET is made for each install (the image's default is
#     the same for everyone).
#   - wallabag:install makes the user wallabag with the password "wallabag";
#     once the app answers, that password is changed to one made for this
#     install, once.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM wallabag/wallabag:2.6.19

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh \
 && command -v curl >/dev/null

LABEL org.opencontainers.image.title="wallabag" \
      org.opencontainers.image.description="wallabag with a per-install secret and password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials
EXPOSE 80
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["wallabag"]
