---
site: https://limnoria.net/
source: https://github.com/linuxserver/docker-limnoria
keywords: [irc, irc bot, supybot, chat bot, bot, limnoria]
---

# Limnoria

Limnoria is an IRC bot written in Python and the successor to Supybot. It joins your channels and adds what you need through plugins: channel management, RSS feeds, karma, quotes, reminders, web titles, games and many more. It has a small web server for plugin pages.

## Features

- Hundreds of plugins
- Channel management and moderation
- RSS feeds, reminders, quotes and karma
- Runs on many networks at once

## How to use

1. Install the app.
2. Open a terminal on ZimaOS and run: docker exec -it -w /config -u abc limnoria limnoria-wizard
3. Answer the questions (network, nick, channels, owner), then restart the app.

## Before you install

Limnoria needs a short setup in a terminal first. Open a terminal and run: docker exec -it -w /config -u abc limnoria limnoria-wizard Restart the app when the wizard is done. Plugins you put in /DATA/AppData/limnoria/config/plugins load on start.
