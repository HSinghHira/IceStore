---
source: https://github.com/huginn/huginn
keywords: [automation, agents, web scraping, monitoring, workflows, IFTTT, Zapier]
screenshots: [Your agents, Agent event flow, Events]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SEED_USERNAME
    group: First admin
    default: "admin"
    description: >-
      The first admin's user name.
  - name: SEED_PASSWORD
    group: First admin
    default: ""
    description: >-
      The first admin's password, 8 characters or more. Empty
      makes one for you (shown in the logs).
  - name: SEED_EMAIL
    group: First admin
    default: ""
    description: >-
      The first admin's email.
  - name: INVITATION_CODE
    group: Sign-up
    default: ""
    description: >-
      The code people need to sign up. Empty makes one for you
      (shown in the logs).
  - name: SKIP_INVITATION_CODE
    group: Sign-up
    default: "false"
    description: >-
      true lets anyone who reaches Huginn sign up without a
      code.
  - name: DOMAIN
    group: Address
    default: "localhost:3000"
    description: >-
      Huginn's address without http, like 192.168.1.20:7190 or
      huginn.example.com. Used in links in emails and
      webhooks.
  - name: FORCE_SSL
    group: Address
    default: "false"
    description: >-
      true sends everyone to https (only behind an https
      reverse proxy).
  - name: SMTP_DOMAIN
    group: Email
    default: ""
    description: >-
      Your email domain, for Huginn's emails.
  - name: SMTP_SERVER
    group: Email
    default: ""
    description: >-
      Mail server address.
  - name: SMTP_PORT
    group: Email
    default: "587"
    description: >-
      Mail server port.
  - name: SMTP_USER_NAME
    group: Email
    default: ""
    description: >-
      Mail server user name.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: SMTP_AUTHENTICATION
    group: Email
    default: "plain"
    description: >-
      plain, login or cram_md5.
  - name: SMTP_ENABLE_STARTTLS_AUTO
    group: Email
    default: "true"
    description: >-
      Use STARTTLS when the server offers it.
  - name: EMAIL_FROM_ADDRESS
    group: Email
    default: ""
    description: >-
      The sender address of Huginn's emails.
  - name: REQUIRE_CONFIRMED_EMAIL
    group: Sign-up
    default: "false"
    description: >-
      true makes new users confirm their email (needs email
      set up).
  - name: AGENT_LOG_LENGTH
    group: Agents
    default: "200"
    description: >-
      How many log lines each agent keeps.
  - name: EVENT_EXPIRATION_CHECK
    group: Agents
    default: "6h"
    description: >-
      How often old events are deleted.
  - name: DO_NOT_SEED
    group: First admin
    default: ""
    description: >-
      1 skips making the admin and example agents (only
      matters on the first start).
  - name: TWITTER_OAUTH_KEY
    group: Services
    default: ""
    description: >-
      Twitter/X app key, for Twitter agents.
  - name: TWITTER_OAUTH_SECRET
    group: Services
    default: ""
    description: >-
      Twitter/X app secret.
---

# Huginn

Huginn lets you build agents that do online tasks for you, like a hackable IFTTT or Zapier on your own server. Agents watch websites, RSS feeds, APIs, weather and email, turn what they find into events, and pass them along chains to filter, combine, send notifications, post to services or call webhooks. This app runs Huginn with its built-in MySQL and gives every install its own secrets and admin password.

## Features

- Dozens of agent types: website, RSS, JSON API, email, weather, webhooks
- Chain agents into scenarios that pass events along
- Notifications by email, Telegram, Slack, Pushover and more
- Scheduling, filtering, de-duplication and digests
- A diagram of how your agents connect
- Import and share scenarios as JSON

## How to use

1. Open the app's logs and find the box marked CREDENTIALS.
2. Sign in as admin with that password. Huginn adds a few example agents.
3. Make a new agent, or import a scenario, and watch its events.

## Before you install

The admin password and the invitation code are in the app's logs (the box marked CREDENTIALS). Anyone who has the code can make an account, so share it only with people you trust.

Set TIMEZONE to your own so scheduled agents run at the right time.
