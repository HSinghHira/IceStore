---
site: https://keeper.sh
source: https://github.com/ridafkih/keeper.sh
screenshots: [Dashboard, Light mode]
keywords: [calendar, calendar sync, caldav, google calendar, outlook, ical, scheduling, mcp, Reclaim, OneCal]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: GOOGLE_CLIENT_ID
    group: Google Calendar
    default: ""
    description: >-
      Client id of your Google OAuth app, needed to use Google Calendar.
  - name: GOOGLE_CLIENT_SECRET
    group: Google Calendar
    default: ""
    description: >-
      Client secret of your Google OAuth app.
  - name: MICROSOFT_CLIENT_ID
    group: Outlook
    default: ""
    description: >-
      Client id of your Microsoft app, needed to use Outlook calendars.
  - name: MICROSOFT_CLIENT_SECRET
    group: Outlook
    default: ""
    description: >-
      Client secret of your Microsoft app.
  - name: OIDC_ISSUER_URL
    group: Sign in with OIDC
    default: ""
    description: >-
      Issuer address of your OIDC provider, like https://id.example.com.
  - name: OIDC_CLIENT_ID
    group: Sign in with OIDC
    default: ""
    description: >-
      Client id from your OIDC provider.
  - name: OIDC_CLIENT_SECRET
    group: Sign in with OIDC
    default: ""
    description: >-
      Client secret from your OIDC provider.
  - name: OIDC_PROVIDER_NAME
    group: Sign in with OIDC
    default: "SSO"
    description: >-
      Name on the sign-in button.
  - name: DISABLE_LOCAL_AUTH
    group: Sign in with OIDC
    default: "false"
    description: >-
      Set to true to turn off password sign-in once OIDC works.
  - name: BETTER_AUTH_SECRET
    group: Secrets
    default: ""
    description: >-
      Signs sessions. Made on the first start.
  - name: ENCRYPTION_KEY
    group: Secrets
    default: ""
    description: >-
      Encrypts saved CalDAV passwords. Made on the first start; never change it afterwards.
---

# Keeper.sh

Keeper.sh copies events between your calendars, so when something is booked in one calendar the others show you as busy too. Connect Google, Outlook, iCloud, CalDAV or iCal links, choose what goes where, and Keeper.sh keeps them in sync. PostgreSQL and Redis run inside the app.

## Features

- Sync busy times or full events between calendars
- Google, Outlook, iCloud, CalDAV and iCal feeds
- Choose sources and destinations for each calendar
- Built-in MCP server so AI assistants can read your calendar
- Sign in with a password, a passkey or your own OIDC provider

## How to use

1. Set PUBLIC_URL to your ZimaOS address before you install.
2. Open Keeper.sh from your dashboard and make an account.
3. Add your calendars as sources and destinations.

## Before you install

**You must set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7780`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7780`, and open Keeper.sh at that address. Then make your account. Google and Outlook calendars need your own OAuth apps (Variables tab); CalDAV, iCloud and iCal links work without them.
