---
name: Doppler
source: https://github.com/HSinghHira/doppler
screenshots: [Stats and live log, Plugins]
keywords: [Discord bot, Discord, music bot, AI chat, moderation, plugins, Lavalink, translation, MEE6]
services:
  - { name: Dashboard, path: /, icon: globe }
variables:
  - name: DISCORD_BOT_TOKEN
    group: Discord
    default: ""
    description: >-
      Your bot's token from the Discord Developer Portal. Normally pasted on
      the setup page instead; a value here is used until the setup page saves
      one.
  - name: DISCORD_CLIENT_SECRET
    group: Discord
    default: ""
    description: >-
      The OAuth2 client secret of the same Discord application, for "Login
      with Discord". Normally pasted on the setup page instead.
  - name: GEMINI_API_KEY
    group: AI keys
    default: ""
    description: >-
      A Google Gemini API key. Saved into the broker's key store on the next
      start; after that Settings > AI Provider in the dashboard owns it.
  - name: DEEPSEEK_API_KEY
    group: AI keys
    default: ""
    description: >-
      A DeepSeek API key, used the same way as GEMINI_API_KEY.
  - name: OPENAI_API_KEY
    group: AI keys
    default: ""
    description: >-
      An OpenAI API key, used the same way as GEMINI_API_KEY.
  - name: YOUTUBE_OAUTH_REFRESH_TOKEN
    group: Music
    default: ""
    description: >-
      A YouTube OAuth refresh token for YouTube playback in the Music
      plugin. Copied into the plugin's settings once; you can also fill it
      in on the Music settings page.
  - name: LAVALINK_PASSWORD
    group: Music
    default: ""
    description: >-
      The Lavalink password. Made for this install on the first start and
      kept in state/secrets.env; set it only to choose your own.
  - name: LAVALINK_URI
    group: Music
    default: ""
    description: >-
      The address of a Lavalink server of your own, like
      http://192.168.1.20:2333. Leave it empty and Doppler starts its own.
  - name: HOST_PROJECT_DIR
    group: Advanced
    default: ""
    description: >-
      Where the /data folder is on the server. Found on its own from the
      Docker socket; set it only if the log says it could not tell.
---

# Doppler

Doppler is a self-hosted Discord bot with a web dashboard for its settings. The bot ships empty: everything you would call a feature is a plugin that you install from the dashboard's Plugins > Browse tab, then turn on, set up and reload while the bot stays connected. One install can run several bots, each in one or more servers. The bots, the web dashboard and the plugin broker run here in one container, each as its own user. It is based on [omka-1337/doppler](https://github.com/omka-1337/doppler).

## Features

- Plugin host: install, turn on, configure and reload plugins without restarting the bot
- Official plugins for music (with a queue and several worker bots), AI chat, message translation, temporary voice channels, moderation, an embed builder and raid protection
- Web dashboard with live stats, the bot's log as it is written and settings forms with channel and role pickers
- One AI provider (Gemini, DeepSeek or OpenAI) shared by every plugin; the keys stay with the broker, outside the process plugin code runs in
- Login with Discord for your server's owner and Administrators, and staff accounts for the people you approve
- Several bots from one home page, each with its own servers, settings and log
<<<<<<< Updated upstream
- Encrypted backup and restore for each bot, by hand or every night with the last 7 kept, and an activity history of who changed what
- Alerts as a Discord message when a bot is offline, a plugin does not work or can be updated, or a nightly backup fails
=======
- Updates from the dashboard: see what is new and press Update; if the new version does not work, the old one comes back with your data as it was
- Encrypted backup and restore for each bot, also every night, and an activity history of who changed what
>>>>>>> Stashed changes
- A diagnostics report for bug reports, with secret values hidden

## How to use

1. Make an application in the [Discord Developer Portal](https://discord.com/developers/applications). Copy the bot token and the OAuth2 client secret, and turn on **Message Content Intent** on the Bot page.
2. Open Doppler at `http://[ZIMAOS-IP-ADDRESS]:8453` and paste both on the setup page.
3. Add the redirect address the setup page shows under **OAuth2 > Redirects**, then log in with Discord.
4. Invite the bot to your server (scopes `bot` and `applications.commands`). The first server it joins becomes its main one; it leaves any other unless you allow more under **Settings > Servers**.
5. Install plugins from **Plugins > Browse**, and pick an AI provider under **Settings > AI Provider** if you want AI chat.

## Before you install

You need a Discord application with a bot token and an OAuth2 client secret; the dashboard won't open past its setup page without both. Turn on **Server Members Intent** too if you want the Server Protect plugin. Every address you open the dashboard from (the IP address, a domain) has to be listed under OAuth2 > Redirects.

Doppler gets the Docker socket. Only its plugin broker uses it, to start the side containers plugins declare (Lavalink for the Music plugin), on Doppler's own network with no published ports, and to replace Doppler with a newer version when an owner presses **Update**. The bot processes, where plugin code runs, get no socket, no AI keys and only read access to the installed plugins, their packages and their sources. Plugins are still Python running inside the bot, so install only plugins you trust. Side containers are removed when Doppler stops and started again when the bot loads its plugins.

Nightly backups (**Settings > Backup**) are in `web/dashboard-data/` in the app's data folder, where plugins cannot read them. They are on the same disk as the bots, so download one now and then.

All settings are in the Variables tab; most are set in the dashboard instead.
