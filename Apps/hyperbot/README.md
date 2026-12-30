---
site: https://github.com/Totgocpro/HyperBot
source: https://github.com/Totgocpro/HyperBot
keywords: [discord, discord bot, moderation, tickets, giveaways, welcome messages, leveling, plugins, MEE6, Carl-bot, Dyno]
services:
  - { name: Dashboard, path: /, icon: globe }
variables:
  - name: ADMIN_PASSWORD
    group: Accounts
    default: ""
    description: >-
      The first admin's password, at least 8 characters. Made on the first start and shown in the CREDENTIALS box (kept in icestore/secrets.env). Only used while HyperBot has no users yet; change it later in the dashboard.
  - name: ADMIN_DISCORD_ID
    group: Accounts
    default: ""
    description: >-
      Your Discord user ID, linked to the first admin. Only used while HyperBot has no users yet. Empty uses the username.
  - name: ENABLE_MESSAGE_EVENTS
    group: Bot
    default: "true"
    description: >-
      Set to false if you did not turn on Message Content Intent. Plugins that read messages, like custom commands and AutoMod, then stop working.
  - name: KLIPY_API_KEY
    group: Plugins
    default: ""
    description: >-
      A Klipy API key, so the Emoji Adder plugin can search GIFs. It can also be set per server in the dashboard.
  - name: TWITCH_CLIENT_ID
    group: Plugins
    default: ""
    description: >-
      Twitch app client ID, for Twitch alerts in the Notifications plugin.
  - name: TWITCH_CLIENT_SECRET
    group: Plugins
    default: ""
    description: >-
      Twitch app client secret, used with TWITCH_CLIENT_ID.
  - name: SPOTIFY_CLIENT_ID
    group: Plugins
    default: ""
    description: >-
      Spotify app client ID, for Spotify links in the Temp Voice music player.
  - name: SPOTIFY_CLIENT_SECRET
    group: Plugins
    default: ""
    description: >-
      Spotify app client secret, used with SPOTIFY_CLIENT_ID.
  - name: YOUTUBE_COOKIES_PATH
    group: Plugins
    default: ""
    description: >-
      Path to a YouTube cookies.txt file, for music that needs a sign-in, like /data/youtube-cookies.txt (put the file in the app's data folder).
---

# HyperBot

HyperBot is a self-hosted Discord bot that you set up from a web dashboard. It comes with 19 plugins, runs several bots at once, and you can add your own plugins as zip files. PostgreSQL and Redis run inside this one app.

## Features

- Moderation with warnings, logs, AutoMod rules and spam detection
- Tickets, welcome messages, giveaways, reminders and custom commands
- Levels, achievements, invite tracking and server statistics
- Temporary voice rooms with music
- If-then automation rules and server backups
- Your own TypeScript plugins, with a settings page made for them

## How to use

1. Open the app log. The box marked CREDENTIALS shows the username and password.
2. Sign in at `http://[ZIMAOS-IP-ADDRESS]:8442`, then add your bot's Client ID and token.
3. Invite the bot with `https://discord.com/oauth2/authorize?client_id=YOUR_CLIENT_ID&scope=bot%20applications.commands&permissions=8` and pick the server in the dashboard. That link makes the bot an administrator; you can give its role fewer permissions afterwards.

## Your own plugins

Make a folder with a `Plugin.json` and a TypeScript file, zip the folder, and import it in the admin panel under Custom Plugins. Restart the app so Discord gets its slash commands. The plugins in upstream's `Plugins` folder are good examples. A plugin runs with full access to your bot, so only import ones you trust.

## Before you install

You need a Discord bot: its Application ID, its token, and the Presence, Server Members and Message Content intents turned on. The admin password is made on the first start and shown in the CREDENTIALS box in the app log. The first start takes about 3 minutes. More settings are in the Variables tab; add them in the app settings.

HyperBot keeps your bot token unencrypted in its database, so keep the data folder private and do not open the app to the internet.

Upstream publishes no image and no releases, so IceStore builds HyperBot from upstream's source at one pinned commit. It runs on amd64 only.
