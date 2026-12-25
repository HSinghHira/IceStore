# syntax=docker/dockerfile:1.7
#
# Luanti server, as upstream ships it, plus:
#   - Minetest Game, so the server has a game to run (upstream's image ships
#     none since Luanti 5.8);
#   - a small web page (BusyBox httpd, TCP 8080) that tells you how to join,
#     so opening the app from the dashboard shows something;
#   - one IceStore start script that writes a short server config on the
#     first start, keeps the world, config and mods in /data, and runs the
#     server as upstream's minetest user.
#
# The daily bumper (update-upstream.yml) moves the Luanti tag below.

FROM ghcr.io/luanti-org/luanti:5.18.1

USER 0:0
# BusyBox setpriv cannot change users; util-linux setpriv can.
# busybox-extras has httpd, for the how-to-join page.
RUN apk add --no-cache setpriv busybox-extras

# Minetest Game 5.8.0, the default game. Players can add more games to
# /data/games.
ADD https://codeload.github.com/luanti-org/minetest_game/tar.gz/refs/tags/5.8.0 /tmp/minetest_game.tar.gz
RUN set -eux; \
    mkdir -p /usr/local/share/luanti/games; \
    tar -xzf /tmp/minetest_game.tar.gz -C /usr/local/share/luanti/games; \
    mv /usr/local/share/luanti/games/minetest_game-5.8.0 /usr/local/share/luanti/games/minetest_game; \
    test -f /usr/local/share/luanti/games/minetest_game/game.conf; \
    rm /tmp/minetest_game.tar.gz

COPY www/ /usr/local/share/icestore/www/
COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="luanti" \
      org.opencontainers.image.description="Luanti server with Minetest Game" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 30000/udp 8080/tcp
WORKDIR /data
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/local/bin/luantiserver"]
