---
source: https://github.com/Greite/speedtest-monitor
screenshots: [Overview]
keywords: [speed test, internet speed, bandwidth, ISP, monitoring, Speedtest Tracker, latency, alerts]
variables:
  - name: SPEEDTEST_ADMIN_EMAIL
    group: Sign-in
    default: ""
    description: >-
      Makes this admin on the first start, with
      SPEEDTEST_ADMIN_PASSWORD.
  - name: SPEEDTEST_ADMIN_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The first admin's password, at least 10 characters.
  - name: SPEEDTEST_PUBLIC_URL
    group: Network
    default: ""
    description: >-
      The public address used in alert links.
  - name: SPEEDTEST_LOCALE
    group: Display
    default: "en-US"
    description: >-
      The locale for dates and times.
  - name: SPEEDTEST_TIMEZONE
    group: Display
    default: "UTC"
    description: >-
      The time zone, like Europe/Paris.
  - name: SPEEDTEST_TEST_DURATION_S
    group: Tests
    default: "10"
    description: >-
      Seconds per download and upload phase.
  - name: SPEEDTEST_PARALLEL_STREAMS
    group: Tests
    default: "8"
    description: >-
      Parallel streams per phase.
  - name: SPEEDTEST_NTFY_URL
    group: Alerts
    default: ""
    description: >-
      Full ntfy address with the topic.
  - name: SPEEDTEST_DISCORD_WEBHOOK
    group: Alerts
    default: ""
    description: >-
      Discord webhook address.
  - name: SPEEDTEST_SLACK_WEBHOOK
    group: Alerts
    default: ""
    description: >-
      Slack webhook address.
  - name: SPEEDTEST_TELEGRAM_BOT_TOKEN
    group: Alerts
    default: ""
    description: >-
      Telegram bot token.
  - name: SPEEDTEST_TELEGRAM_CHAT_ID
    group: Alerts
    default: ""
    description: >-
      Telegram chat id.
  - name: SPEEDTEST_WEBHOOK_URL
    group: Alerts
    default: ""
    description: >-
      A generic webhook address.
  - name: SPEEDTEST_SMTP_HOST
    group: Email
    default: ""
    description: >-
      SMTP server for alert mail.
  - name: SPEEDTEST_SMTP_PORT
    group: Email
    default: "587"
    description: >-
      SMTP port.
  - name: SPEEDTEST_SMTP_USER
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: SPEEDTEST_SMTP_PASS
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: SPEEDTEST_SMTP_FROM
    group: Email
    default: ""
    description: >-
      The sender address.
  - name: SPEEDTEST_SMTP_TO
    group: Email
    default: ""
    description: >-
      Who gets the alert mail.
  - name: SPEEDTEST_OIDC_ISSUER
    group: Single sign-on
    default: ""
    description: >-
      Your OIDC issuer address.
  - name: SPEEDTEST_OIDC_CLIENT_ID
    group: Single sign-on
    default: ""
    description: >-
      OIDC client id.
  - name: SPEEDTEST_OIDC_CLIENT_SECRET
    group: Single sign-on
    default: ""
    description: >-
      OIDC client secret.
---

# Speedtest Monitor

Speedtest Monitor runs a download, upload and latency test every few minutes and keeps the results. Its dashboard shows live charts and the history, and it can alert you by ntfy, Discord, Slack, Telegram, email or webhook when the speed drops below what you pay for. It has user accounts and single sign-on.

## Features

- Scheduled speed tests with live progress
- History charts for download, upload, latency and jitter
- Alerts by ntfy, Discord, Slack, Telegram, email or webhook
- User accounts and OIDC single sign-on
- Tunable streams and test length for fast links

## How to use

1. Set BETTER_AUTH_URL in the app settings to http://[ZIMAOS-IP-ADDRESS]:8717 with your own IP address.
2. Open http://[ZIMAOS-IP-ADDRESS]:8717 and make the first admin in the setup page.
3. Watch the first test run on the dashboard.

## Before you install

Before you install: set BETTER_AUTH_URL to the address you open the app at, with your ZimaOS IP in place of [ZIMAOS-IP-ADDRESS]. Sign-in fails without it. More settings are in the Variables tab; add them in the app settings.
