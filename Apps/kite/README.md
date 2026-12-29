---
site: https://kite.onl
source: https://github.com/merlinfuchs/kite
screenshots: [Flow editor, Flow AI building a flow, Block settings]
keywords: [discord bot, bot maker, no-code, slash commands, automation, discord, flow editor, BotGhost, MEE6]
services:
  - { name: Kite dashboard, path: /, icon: globe }
variables:
  - name: KITE_OPENAI__API_KEY
    group: AI
    default: ""
    description: >-
      OpenAI API key for the AI blocks and the flow AI that builds flows from
      a description. Without it, those features are off.
  - name: KITE_OPENROUTER__API_KEY
    group: AI
    default: ""
    description: >-
      OpenRouter API key for the AI blocks that make a choice, like AI Choice.
  - name: KITE_ASSISTANT__MODEL
    group: AI
    default: "gpt-6-luna"
    description: >-
      OpenAI model the flow AI uses.
  - name: KITE_ENGINE__MAX_CREDITS
    group: Limits
    default: "10000"
    description: >-
      Most credits one run of a flow may use. The monthly limits and the
      other plan limits are in /data/kite/kite.toml.
  - name: KITE_ENGINE__MAX_OPERATIONS
    group: Limits
    default: "1000"
    description: >-
      Most blocks one run of a flow may run.
  - name: KITE_API__SECURE_COOKIES
    group: Sign-in
    default: "false"
    description: >-
      Set to true behind an https reverse proxy. It is turned on by itself when
      PUBLIC_URL starts with https://.
  - name: KITE_DISCORD__PROXY_URL
    group: Network
    default: ""
    description: >-
      Address of a Discord API proxy such as nirn-proxy, like
      http://192.168.1.20:8888. Leave it empty to talk to Discord directly.
  - name: KITE_ENGINE__HTTP_PROXY_URL
    group: Network
    default: ""
    description: >-
      HTTP proxy that the HTTP Request block sends its requests through.
---

# Kite

Kite lets you build your own Discord bot without writing code. Slash commands, buttons, select menus and event listeners are made as flows of blocks in a visual editor, and your bots run on your own server. This all-in-one image has PostgreSQL and Silo S3 storage inside.

## Features

- Visual flow editor for slash commands, buttons, menus and modals
- Blocks for messages, members, roles, channels, threads, polls and voice
- Conditions, loops, error handling and stored variables
- Event listeners on Discord events, on a schedule or from a webhook
- HTTP request and AI blocks to connect your bot to other services
- Templates you can import from the kite.onl marketplace

## How to use

1. Create an application in the [Discord Developer Portal](https://discord.com/developers/applications).
2. Under **OAuth2**, add two redirects: `http://[ZIMAOS-IP-ADDRESS]:8425/v1/auth/login/callback` and `http://[ZIMAOS-IP-ADDRESS]:8425/v1/auth/install/callback`, with your ZimaOS IP.
3. Set `PUBLIC_URL`, `KITE_DISCORD__CLIENT_ID` and `KITE_DISCORD__CLIENT_SECRET` in the app settings and install.
4. Open Kite, sign in with Discord, create an app and give it a bot token. Then build commands and event listeners.

## Before you install

**Kite needs your own Discord application, and `PUBLIC_URL` must be set first.** `PUBLIC_URL` starts as `http://[ZIMAOS-IP-ADDRESS]:8425`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:8425`, or use your own https address behind a reverse proxy. Discord only sends people back to the redirect addresses listed in your Discord application, so the two redirects must start with exactly that `PUBLIC_URL`. Until the Client ID and Client Secret are set, Kite shows a setup page instead of starting. The first start takes about two minutes.

Kite's upstream says self-hosting is not officially supported, so ask IceStore, not Kite's Discord, if the app does not start. On your own server every Kite app gets a "Self-hosted" plan with high limits instead of kite.onl's small free plan; change the limits in `/data/kite/kite.toml` with the Files app and restart Kite. Any other Kite setting can be added in the app settings as `KITE_SECTION__KEY` (for example `KITE_OPENAI__API_KEY`). The most useful ones are in the Variables tab.
