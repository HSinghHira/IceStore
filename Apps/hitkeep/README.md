---
source: https://github.com/HitKeep/hitkeep
keywords: [web analytics, analytics, privacy, website stats, Google Analytics]
screenshots: [Dashboard, Ecommerce]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: HITKEEP_PUBLIC_URL
    group: Web
    default: "http://localhost:8080"
    description: >-
      The address people and websites use, like
      http://[ZIMAOS-IP-ADDRESS]:7235 or
      https://analytics.example.com.
  - name: HITKEEP_TRUSTED_PROXIES
    group: Web
    default: ""
    description: >-
      Network of your reverse proxy, like 172.16.0.0/12, so
      real visitor addresses are used.
  - name: HITKEEP_MAIL_HOST
    group: Email
    default: ""
    description: >-
      Mail server for invites, password resets and reports.
  - name: HITKEEP_MAIL_PORT
    group: Email
    default: "587"
    description: >-
      Mail server port.
  - name: HITKEEP_MAIL_USERNAME
    group: Email
    default: ""
    description: >-
      Mail server user name.
  - name: HITKEEP_MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: HITKEEP_MAIL_FROM_ADDRESS
    group: Email
    default: "hitkeep@localhost"
    description: >-
      From address for emails.
  - name: HITKEEP_BACKUP_INTERVAL
    group: Backups
    default: "60"
    description: >-
      Minutes between backups.
  - name: HITKEEP_BACKUP_RETENTION
    group: Backups
    default: "24"
    description: >-
      How many backups to keep.
  - name: HITKEEP_AI_ENABLED
    group: AI
    default: "false"
    description: >-
      Turn on the Ask AI assistant.
  - name: HITKEEP_AI_PROVIDER
    group: AI
    default: ""
    description: >-
      AI provider, like openai.
  - name: HITKEEP_AI_MODEL
    group: AI
    default: ""
    description: >-
      AI model name.
  - name: HITKEEP_AI_API_KEY
    group: AI
    default: ""
    description: >-
      AI provider API key.
  - name: HITKEEP_JWT_SECRET
    group: Advanced
    default: "(made for you)"
    description: >-
      Key that signs sign-ins. Blank means one is made and
      kept.
---

# HitKeep

HitKeep is privacy-first web analytics in one small program. Add one script to your sites and see page views, visitors, referrers, goals, funnels, ecommerce revenue, UTM campaigns, Web Vitals and AI-agent traffic in a fast dashboard, without cookies or visitor profiles. It keeps its own backups and archives, and can answer questions about your numbers with an optional AI assistant.

## Features

- Page views, sources and devices without cookies
- Goals, funnels and custom events
- Ecommerce revenue and UTM campaigns
- Web Vitals and AI-agent traffic
- Teams, several sites and shared reports
- Built-in backups and archives

## How to use

1. Open the app and make the first account.
2. Add a site and copy its tracking script.
3. Put the script in your website's pages.

## Before you install


