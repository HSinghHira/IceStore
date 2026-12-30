---
site: https://github.com/DerKezorm/nexpulse
source: https://github.com/DerKezorm/nexpulse
screenshots: [Live, History, Schedule]
keywords: [speed test, internet speed, Speedtest Tracker, bandwidth, ISP, monitoring, LibreSpeed]
variables:
  - name: NEXPULSE_PUBLIC_URL
    group: Address
    default: ""
    description: >-
      The address people use to reach nexpulse, for links and
      sign-in providers. It can also be set in the app.
  - name: NEXPULSE_TRUSTED_PROXIES
    group: Address
    default: ""
    description: >-
      The address or network of your reverse proxy, so the real
      visitor address is used.
  - name: NEXPULSE_SECRET_KEY
    group: Security
    default: ""
    description: >-
      The key that protects sign-ins and stored passwords. Empty
      means it is made on first start in /data/secret.key.
  - name: NEXPULSE_COOKIE_SECURE
    group: Security
    default: "auto"
    description: >-
      Set on when you reach the app only through an https proxy.
---

# nexpulse

nexpulse is a speed test tracker for the homelab. It measures your line on a schedule with Cloudflare, LibreSpeed or Ookla, shows every test live and keeps the history with charts. It sends an alert over ntfy, Gotify or a webhook when the line is slower than your plan.

## Features

- Speed tests on a schedule
- Cloudflare, LibreSpeed or Ookla
- Every test shown live
- History with charts
- Alerts over ntfy, Gotify or a webhook
- Optional password and API

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8648 in your browser.
2. Start a test, then add a schedule.

## Before you install

There is no account and no password at first. Set a password under Settings, Access and API before you open it to the internet. Back up the data folder. It holds the database and the key nexpulse made for itself on first start. More settings are in the Variables tab; add them in the app settings.
