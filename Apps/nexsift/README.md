---
site: https://github.com/DerKezorm/nexsift
source: https://github.com/DerKezorm/nexsift
screenshots: [Inbox, Sources, Rules]
keywords: [notifications, Gotify, ntfy, alerts, homelab, syslog, webhook, Apprise]
variables:
  - name: NEXSIFT_PUBLIC_URL
    group: Address
    default: ""
    description: >-
      The address people use to reach nexsift, for links and
      sign-in providers. It can also be set in the app.
  - name: NEXSIFT_TRUSTED_PROXIES
    group: Address
    default: ""
    description: >-
      The address or network of your reverse proxy, so the real
      visitor address is used.
  - name: NEXSIFT_SECRET_KEY
    group: Security
    default: ""
    description: >-
      The key that protects sign-ins and stored passwords. Empty
      means it is made on first start in /data/secret.key.
  - name: NEXSIFT_COOKIE_SECURE
    group: Security
    default: "auto"
    description: >-
      Set on when you reach the app only through an https proxy.
---

# nexsift

nexsift is a filter for your homelab notifications. Your services send to nexsift instead of to your phone, through doors that answer like Gotify, ntfy, a Discord webhook, SMTP or syslog. It sorts everything into one inbox, bundles the routine and passes on only what matters.

## Features

- One inbox for every notification
- Doors that answer like Gotify, ntfy, Discord, SMTP and syslog
- Rules that bundle the routine
- Only what matters goes to your phone
- Sends on through ntfy, Gotify, Telegram, Apprise or Web Push
- Quiet hours and summaries

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8649 in your browser.
2. Follow the setup and make your account. The first account runs the server.

## Before you install

Make your account right after the install. Until then anyone on your network who opens the page could make it. Back up the data folder. It holds the database and the key nexsift made for itself on first start. Point your services at ports 8650 for Gotify, 8651 for ntfy and 8652 for SMTP. The sources page shows each address. More settings are in the Variables tab; add them in the app settings.
