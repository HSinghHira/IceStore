---
site: https://hermesagent.com/
source: https://github.com/NousResearch/hermes-agent
screenshots: [Inbox session, Weekly status session, Dark theme]
keywords: [ai agent, assistant, chatbot, telegram bot, discord bot, llm, memory, OpenClaw]
variables:
  - name: HERMES_DASHBOARD_BASIC_AUTH_USERNAME
    group: Dashboard
    default: "admin"
    description: >-
      The dashboard user name.
  - name: HERMES_DASHBOARD_BASIC_AUTH_PASSWORD
    group: Dashboard
    default: ""
    description: >-
      Set your own dashboard password. Blank uses the one made on the first start.
  - name: HERMES_DASHBOARD_PORT
    group: Dashboard
    default: "9119"
    description: >-
      The dashboard port inside the container.
  - name: OPENROUTER_API_KEY
    group: Models
    default: ""
    description: >-
      Your OpenRouter API key.
  - name: OPENAI_API_KEY
    group: Models
    default: ""
    description: >-
      Your OpenAI API key.
  - name: ANTHROPIC_API_KEY
    group: Models
    default: ""
    description: >-
      Your Anthropic API key.
  - name: TELEGRAM_BOT_TOKEN
    group: Chat apps
    default: ""
    description: >-
      A Telegram bot token from BotFather.
  - name: DISCORD_BOT_TOKEN
    group: Chat apps
    default: ""
    description: >-
      A Discord bot token.
---

# Hermes Agent

Hermes Agent is a personal AI agent from Nous Research. It remembers what you tell it, writes its own skills after hard tasks, runs scheduled jobs and answers you on Telegram, Discord, Slack, WhatsApp, Signal and other chat apps. It works with Nous Portal, OpenRouter, OpenAI, a local model server or any other OpenAI-style endpoint. This app runs the gateway and its web dashboard.

## Features

- Long-term memory and self-written skills
- Scheduled tasks in plain language
- Telegram, Discord, Slack, WhatsApp, Signal and more
- Any model provider or local model
- Web dashboard for settings and sessions

## How to use

1. Open the app's log and copy the dashboard password from the CREDENTIALS box.
2. Open http://[ZIMAOS-IP-ADDRESS]:8369 and sign in as admin.
3. Pick a model provider and add its API key.
4. Connect a chat app and send Hermes a message.

## Before you install

After installing, open the app's log. The CREDENTIALS box shows the dashboard password. You need an API key from a model provider (Nous Portal, OpenRouter, OpenAI and others) or a local model server. The image is large (about 4 GB), so the first download takes a while.
