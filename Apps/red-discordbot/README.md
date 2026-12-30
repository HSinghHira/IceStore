---
site: https://discord.red
source: https://github.com/Cog-Creators/Red-DiscordBot
screenshots: [User info in Discord, Cleaning up messages, Red starting up with its invite link]
keywords: [discord bot, discord, moderation, music bot, trivia, economy, stream alerts, cogs, MEE6, Dyno]
services:
  - { name: Status page, path: /, icon: info }
variables:
  - name: RED_OWNER
    group: Owners
    default: ""
    description: >-
      The Discord user ID of the bot owner. Leave it empty and Red uses the
      owner of the Discord application (or its team, see below).
  - name: RED_CO_OWNERS
    group: Owners
    default: ""
    description: >-
      Discord user IDs of extra owners, with spaces between them. Owners can
      run every command, including installing cogs, so add only people you
      trust.
  - name: RED_TEAM_MEMBERS_ARE_OWNERS
    group: Owners
    default: "false"
    description: >-
      Set to true to make every member of the Discord team that owns the
      application an owner of the bot.
  - name: RED_MENTIONABLE
    group: Commands
    default: "false"
    description: >-
      Set to true so people can also use commands by mentioning the bot,
      like @Red help, as well as with the prefix.
  - name: RED_DEBUG
    group: Logging
    default: "false"
    description: >-
      Set to true for a much longer log, when you need to find out why
      something does not work.
  - name: RED_EXTRA_ARGS
    group: Advanced
    default: ""
    description: >-
      More options for the redbot command, with spaces between them, like
      --no-cogs or --disable-intent presences. Every option is listed with
      redbot --help in the app's terminal.
---

# Red-DiscordBot

Red is a Discord bot you run on your own server. It is modular: it comes with moderation, music, trivia, an economy, custom commands and stream alerts, and you add more by installing cogs (add-ons) from community repos, right from Discord, without writing code. Hundreds of cogs are listed at [index.discord.red](https://index.discord.red).

Red has no website of its own: you talk to it in Discord. IceStore adds a small status page that shows whether Red is running, the setup steps and the end of Red's log, including the invite link for your bot.

## Features

- Moderation: kick, ban, temporary bans, mutes, warnings, a mod log, slow mode and word filters
- Music from YouTube, SoundCloud, Twitch and more with the Audio cog (Java is built in)
- Trivia with many ready-made lists, an economy with a bank and slots, and custom commands
- Aliases, permissions per command, role, channel or server, and reports
- Twitch, YouTube, Picarto and Kick stream alerts
- Install, update and remove community cogs from Discord with the Downloader cog
- Slash commands, and over 15 languages

## How to use

1. Make a Discord application and bot (see below) and put its token in `RED_TOKEN`.
2. Open Red from your dashboard. Once Red has signed in, the log on the status page shows an **Invite URL**. Open it to add Red to your server.
3. In your server, type `!help` (or your own prefix and `help`).
4. Load the cogs you want, for example `!load audio`, `!load mod` and `!load trivia`. `!cogs` lists them all.
5. Find more cogs at [index.discord.red](https://index.discord.red), then add them with `!load downloader`, `!repo add <name> <url>` and `!cog install <name> <cog>`.

## Before you install

Red needs a Discord bot token. It waits, and the status page says so, until one is set.

1. Open the [Discord Developer Portal](https://discord.com/developers/applications) and click **New Application**.
2. Open **Bot**, click **Reset Token** and copy the token into `RED_TOKEN`.
3. On the same **Bot** page, turn on **Presence Intent**, **Server Members Intent** and **Message Content Intent**. Red needs them for prefix commands and moderation.
4. Pick a prefix in `RED_PREFIX`. The default is `!`, so commands look like `!help`. Several prefixes can be given with spaces between them.

The owner of the Discord application is the owner of the bot. To make someone else the owner, set `RED_OWNER` to their Discord user ID (Variables tab).

`RED_PREFIX` is set again each time the app starts. To use a prefix set in Discord with `!set prefix` instead, leave `RED_PREFIX` empty.

## Your data

Everything is in `/DATA/AppData/red-discordbot/data`:

- `red` is the Red instance: its settings (JSON files in `red/core` and `red/cogs`), installed cogs, their Python packages and the log in `red/core/logs`.
- `config` holds Red's list of instances.

Back up the whole folder to keep your bot. Red's own `!backup` command and `redbot-setup backup icestore` from the app's terminal work too.

## Notes

- This image runs Red 3.5 on Python 3.11, with git, build tools (for cogs that compile code) and Java 17 (for Audio). It is about 1.2 GB because of them.
- The Audio cog downloads and runs its own Lavalink server inside the container the first time you play music. It needs no port.
- `!restart` restarts Red at once. `!shutdown` turns Red off until you restart the app in ZimaOS.
- Red itself is updated with the app. Do not use `pip` in the app's terminal to update it.
