---
site: https://github.com/GHJJ123/brainrotguard
source: https://github.com/GHJJ123/brainrotguard
screenshots: [Home, Search, Watch, Activity]
keywords: [parental control, YouTube, kids, Telegram, approval, screen time, family]
services:
  - { name: Kids' page, path: /, icon: globe }
variables:
  - name: BRG_TELEGRAM_API_URL
    group: Telegram
    default: "https://api.telegram.org"
    description: >-
      Your own Telegram Bot API server or relay.
  - name: BRG_LOCALE
    group: General
    default: "en"
    description: >-
      Language: en or nb.
  - name: BRG_TIME_FORMAT
    group: General
    default: "locale"
    description: >-
      locale, 12h or 24h.
  - name: BRG_LOG_LEVEL
    group: General
    default: "info"
    description: >-
      debug, info, warning or error.
  - name: BRG_EMBED_HOST
    group: General
    default: "https://www.youtube-nocookie.com"
    description: >-
      Player origin; set https://www.youtube.com if YouTube asks to
      confirm you are not a bot.
  - name: BRG_YOUTUBE_MAX_RESULTS
    group: General
    default: "50"
    description: >-
      Most search results.
  - name: BRG_SHORTS_ENABLED
    group: General
    default: "false"
    description: >-
      Show a Shorts row.
  - name: BRG_DAILY_LIMIT_MINUTES
    group: Limits
    default: "0"
    description: >-
      Daily watch limit in minutes; 0 is no limit.
  - name: BRG_NOTIFY_ON_LIMIT
    group: Limits
    default: "true"
    description: >-
      Telegram message when the limit is reached.
---

# BrainRotGuard

BrainRotGuard puts you in charge of what your kids watch on YouTube. They get a simple page on their tablet to search and request videos; you get a Telegram message with the thumbnail, title, channel and length and tap Approve or Deny. Approved videos start playing on their device right away. Allow whole channels, set daily watch limits and schedules, and see their activity, all from the Telegram chat.

## Features

- Kids search and request videos on a simple page
- Approve or deny each video from Telegram with one tap
- Allow or block whole channels
- Daily watch limits and schedules
- Activity history and update notices in Telegram
- Optional PIN and several kid profiles
- Plays through youtube-nocookie.com

## How to use

1. Create a Telegram bot with @BotFather and copy its token.
2. Find your Telegram chat ID (the setup guide shows how).
3. Fill in BRG_BOT_TOKEN and BRG_ADMIN_CHAT_ID in the app settings and restart.
4. Open the page on your child's tablet; requests come to your Telegram.

## Before you install

You need a **Telegram bot token** (from @BotFather) and **your Telegram chat ID** for approvals; the [setup guide](https://github.com/GHJJ123/brainrotguard/blob/main/docs/setup.md) shows how to get both. Put them in `BRG_BOT_TOKEN` and `BRG_ADMIN_CHAT_ID`, and set `BRG_BASE_URL` to `http://[ZIMAOS-IP-ADDRESS]:7945` so the links in Telegram open. Also lock down your child's device so they can't open YouTube directly.
