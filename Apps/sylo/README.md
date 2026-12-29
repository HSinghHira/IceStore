---
site: https://sylobot.com/
source: https://github.com/Ferdinand99/Sylo
screenshots: [Server overview, Setup wizard, Leveling settings, Leaderboard]
keywords: [discord, bot, moderation, tickets, modmail, leveling, fluxer, MEE6, Dyno, Carl-bot]
variables:
  - name: DISCORD_CLIENT_SECRET
    group: Dashboard login
    default: ""
    description: >-
      The Client Secret from your Discord app's OAuth2 page. Set it to make the dashboard ask for "Log in with Discord".
      Also add http://[ZIMAOS-IP-ADDRESS]:8420/auth/discord/callback under Redirects on that page.
  - name: OWNER_IDS
    group: Dashboard login
    default: ""
    description: >-
      Your Discord user id (several with commas). Only these accounts can open the Health page (status, error log, backup and restore) once login is on.
  - name: DASHBOARD_URL
    group: Dashboard login
    default: ""
    description: >-
      The address people use to reach Sylo, like http://[ZIMAOS-IP-ADDRESS]:8420 or https://sylo.example.com.
      Needed behind a reverse proxy, and for captcha, ban appeal and web ticket links.
  - name: TRUST_PROXY
    group: Dashboard login
    default: ""
    description: >-
      Which proxies may pass on the visitor's address: false, a number of hops, or proxy addresses. Set it to your proxy's address when DASHBOARD_URL is set.
  - name: SESSION_SECRET
    group: Dashboard login
    default: ""
    description: >-
      Signs the login cookie. Leave it blank: Sylo makes one and keeps it in the data folder.
  - name: DISCORD_DEV_GUILD_IDS
    group: Discord
    default: ""
    description: >-
      Server ids that get the slash commands at once, for testing. Blank registers them everywhere, which can take up to an hour.
  - name: DISCORD_SHARD_COUNT
    group: Discord
    default: "auto"
    description: >-
      Gateway shards. Leave it on auto; it stays at 1 below about 2,500 servers.
  - name: INTENT_GUILD_MEMBERS
    group: Discord
    default: "true"
    description: >-
      Ask for the Server Members intent (logging, welcome, roles, levels). Set to false if you didn't turn it on in the Developer Portal.
  - name: INTENT_MESSAGE_CONTENT
    group: Discord
    default: "true"
    description: >-
      Ask for the Message Content intent (logging, autoresponder, counting, automod, starboard).
  - name: INTENT_GUILD_PRESENCES
    group: Discord
    default: "false"
    description: >-
      Ask for the Presence intent, for the Live role and the online members counter. Turn it on in the Developer Portal first.
  - name: DEV_LOG_CHANNEL_ID
    group: Discord
    default: ""
    description: >-
      A channel id where Sylo posts its own errors.
  - name: FLUXER_TOKEN
    group: Fluxer (experimental)
    default: ""
    description: >-
      Bot token from your Fluxer application. Set it to run Sylo on Fluxer too, or instead of Discord (then leave DISCORD_TOKEN blank).
  - name: FLUXER_CLIENT_ID
    group: Fluxer (experimental)
    default: ""
    description: >-
      The Fluxer application id. Needed with FLUXER_TOKEN.
  - name: FLUXER_CLIENT_SECRET
    group: Fluxer (experimental)
    default: ""
    description: >-
      Adds "Log in with Fluxer" to the dashboard. Add <DASHBOARD_URL>/auth/fluxer/callback as a redirect URL in the Fluxer app.
  - name: FLUXER_OWNER_IDS
    group: Fluxer (experimental)
    default: ""
    description: >-
      Your Fluxer user id(s), like OWNER_IDS for Discord.
  - name: FLUXER_WEB_URL
    group: Fluxer (experimental)
    default: ""
    description: >-
      The address of a self-hosted Fluxer, like https://chat.example.com. Blank uses the hosted Fluxer.
  - name: COMMAND_PREFIX
    group: Fluxer (experimental)
    default: "!"
    description: >-
      The chat command prefix on Fluxer, 1 to 5 characters. Each server can change it in Settings.
  - name: TURNSTILE_SITE_KEY
    group: Verification captcha
    default: ""
    description: >-
      Cloudflare Turnstile site key. With the secret key and DASHBOARD_URL set, the Verification module can use a captcha.
  - name: TURNSTILE_SECRET_KEY
    group: Verification captcha
    default: ""
    description: >-
      Cloudflare Turnstile secret key.
  - name: TWITCH_CLIENT_ID
    group: Alerts and feeds
    default: ""
    description: >-
      Client id of a free app from dev.twitch.tv/console, for Twitch go-live alerts.
  - name: TWITCH_CLIENT_SECRET
    group: Alerts and feeds
    default: ""
    description: >-
      Client secret of that Twitch app.
  - name: KICK_CLIENT_ID
    group: Alerts and feeds
    default: ""
    description: >-
      Client id of a free app from kick.com/settings/developer, for Kick go-live alerts.
  - name: KICK_CLIENT_SECRET
    group: Alerts and feeds
    default: ""
    description: >-
      Client secret of that Kick app.
  - name: ITAD_API_KEY
    group: Alerts and feeds
    default: ""
    description: >-
      A free IsThereAnyDeal key. Adds Steam, GOG and other stores to Free games, which is Epic only without it.
  - name: ALLOW_PRIVATE_URLS
    group: Alerts and feeds
    default: "false"
    description: >-
      Set to true to let feeds and welcome images come from addresses on your own network.
  - name: GAMETOOLS_API_BASE
    group: Alerts and feeds
    default: "https://api.gametools.network"
    description: >-
      The stats service the Game stats module asks.
  - name: STATS_CACHE_TTL_MINUTES
    group: Alerts and feeds
    default: "5"
    description: >-
      How many minutes a game stats lookup is kept.
  - name: APPLE_KEY_ID
    group: App Store Connect alerts
    default: ""
    description: >-
      App Store Connect API key id, for the owner-only App Store Connect module.
  - name: APPLE_ISSUER_ID
    group: App Store Connect alerts
    default: ""
    description: >-
      Issuer id of a team key. Leave blank for a personal key.
  - name: APPLE_PRIVATE_KEY
    group: App Store Connect alerts
    default: ""
    description: >-
      The .p8 key: the PEM text, the PEM on one line with \n, or base64 of the file.
  - name: APPLE_VENDOR_NUMBER
    group: App Store Connect alerts
    default: ""
    description: >-
      Vendor number for the daily downloads summary.
  - name: BACKUP_INTERVAL_HOURS
    group: Backups
    default: "24"
    description: >-
      Hours between database backups. 0 turns the scheduled backup off.
  - name: BACKUP_RETENTION
    group: Backups
    default: "14"
    description: >-
      How many backups to keep in the data folder.
  - name: BACKUP_WEBDAV_URL
    group: Backups
    default: ""
    description: >-
      A WebDAV folder (a Nextcloud folder, say) that gets a copy of every backup.
  - name: BACKUP_WEBDAV_USER
    group: Backups
    default: ""
    description: >-
      WebDAV user name.
  - name: BACKUP_WEBDAV_PASS
    group: Backups
    default: ""
    description: >-
      WebDAV password. Use an app password.
  - name: PUSH_RELAY_URL
    group: Sylo iPhone app
    default: "https://app.sylobot.com"
    description: >-
      Where new ticket notifications for the Sylo iPhone app are sent. Set it empty to turn them off.
  - name: PIGEON_URL
    group: Sylo iPhone app
    default: ""
    description: >-
      Postal Pigeon push relay (https://pigeon.hedgerow.tools), which passes on notifications with no text in them.
  - name: UPDATE_CHECK
    group: Other
    default: "on"
    description: >-
      Shows "Update available" in the dashboard when a new release is out. Set to off to never ask GitHub.
  - name: BOT_ERROR_DSN
    group: Other
    default: ""
    description: >-
      Send the bot's errors to your own Sentry or Keen Kestrel. Blank sends nothing.
  - name: DASHBOARD_ERROR_DSN
    group: Other
    default: ""
    description: >-
      Send the dashboard's browser errors to your own Sentry or Keen Kestrel.
  - name: CSP_REPORT_ONLY
    group: Other
    default: "0"
    description: >-
      Set to 1 to only report the dashboard's Content-Security-Policy instead of enforcing it.
  - name: LOG_LEVEL
    group: Other
    default: "info"
    description: >-
      debug, info, warn or error.
  - name: LOG_FORMAT
    group: Other
    default: "text"
    description: >-
      text or json.
---

# Sylo

Sylo is an all-in-one Discord bot you run yourself. Moderation, levels, tickets, welcome messages, giveaways, stream alerts and 40 more modules are set up from one web dashboard, with no paid tier. Everything is kept in one SQLite file in your app folder. It can also run on Fluxer.

## Features

- Warnings, timeouts, bans and a case log, with auto-moderation and a captcha gate
- Tickets: members DM the bot and staff answer from the dashboard
- Levels and XP with role rewards and a public leaderboard
- Twitch, YouTube, Kick, RSS, Reddit, Bluesky and GitHub alerts
- Welcome cards, birthdays, giveaways, polls, starboard and reminders
- Daily database backups, /mydata and /forget for members

## How to use

1. Make an app at discord.com/developers/applications. Copy the bot token and the Application ID.
2. Put them in DISCORD_TOKEN and DISCORD_CLIENT_ID in the app settings and start the app.
3. Invite the bot to your server with OAuth2, URL Generator, scopes bot and applications.commands.
4. Open Sylo from your dashboard at `http://[ZIMAOS-IP-ADDRESS]:8420` and turn on the modules you want.

## Before you install

**You must fill in `DISCORD_TOKEN` and `DISCORD_CLIENT_ID`, or Sylo keeps restarting.** Make an app at discord.com/developers/applications, press Reset Token on its Bot page, and turn on Server Members Intent and Message Content Intent there too. The Application ID is on the General Information page.

The dashboard has no login until you set `DISCORD_CLIENT_SECRET` (and add `http://[ZIMAOS-IP-ADDRESS]:8420/auth/discord/callback` under Redirects on the OAuth2 page), so keep it on your home network until then. Set `OWNER_IDS` to your Discord user id to reach the Health page. Stream alerts, captcha, Fluxer and backup settings are in the Variables tab; add them in the app settings.
