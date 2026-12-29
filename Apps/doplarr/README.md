---
site: https://github.com/activexray/doplarr_rs
source: https://github.com/linuxserver/docker-doplarr_rs
screenshots: [Requesting a series in Discord]
keywords: [discord, bot, requests, sonarr, radarr, overseerr, seerr, media requests]
---

# Doplarr

Doplarr is a Discord bot for your media server. People in your Discord type /request with a film or series name, pick the right one, and Doplarr adds it to Sonarr, Radarr or Seerr. It is the Rust version of the original Doplarr and keeps its settings in one config.toml file. A small status page from IceStore shows whether it runs, what is left to set up and the end of its log.

## Features

- /request films and series from Discord
- Works with Sonarr, Radarr and Seerr
- Quality profiles and 4K servers
- Answers only the person who asked, or the whole channel
- Status page with the bot log

## How to use

1. Make a bot at discord.com/developers, copy its token and invite it to your server.
2. Open /DATA/AppData/doplarr/config/config.toml in the Files app.
3. Fill in discord_token and the address and API key of Sonarr, Radarr or Seerr.
4. Restart the app. In Discord, type /request.

## Before you install

Doplarr needs a Discord bot token and Sonarr, Radarr or Seerr. Fill them in /DATA/AppData/doplarr/config/config.toml after install. Use your ZimaOS address for Sonarr and Radarr in config.toml, not localhost.
