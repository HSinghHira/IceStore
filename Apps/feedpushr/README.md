---
site: https://github.com/ncarlier/feedpushr
source: https://github.com/ncarlier/feedpushr
screenshots: [Feeds]
keywords: [rss, atom, feeds, feed aggregator, webhook, OPML, IFTTT]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: FP_DELAY
    group: Feeds
    default: "1m"
    description: >-
      How long to wait between two checks of the same feed, like 5m or 1h.
  - name: FP_TIMEOUT
    group: Feeds
    default: "5s"
    description: >-
      How long to wait for a feed to answer.
  - name: FP_PUBLIC_URL
    group: Feeds
    default: ""
    description: >-
      The address other servers use to reach Feedpushr, needed for
      PubSubHubbub, like http://[ZIMAOS-IP-ADDRESS]:7345
  - name: FP_AUTHN
    group: Security
    default: ""
    description: >-
      Path to an htpasswd file inside the container (like /data/.htpasswd)
      to ask for a sign-in.
  - name: FP_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      How much it writes to the log: debug, info, warn or error.
---

# Feedpushr

Feedpushr is a small feed daemon. It reads your RSS and Atom feeds on a schedule, runs new items through filters and sends them on to outputs like a webhook, email, a chat app or another reader.

## Features

- Add feeds by hand or import an OPML file
- Filters to change or drop items before they go out
- Outputs for webhooks, email, readflow and more
- Real-time updates through PubSubHubbub when a feed has it
- A web page to manage everything, plus a REST API

## How to use

1. Open Feedpushr from the your dashboard.
2. Add a feed, or import an OPML file from your old reader.
3. Add an output, like a webhook, and turn it on.

## Before you install

Nothing needs to be set. Feedpushr has no sign-in by default, so anyone on your network can change your feeds; keep it on your home network, or add an htpasswd file and set `FP_AUTHN` (Variables tab).
