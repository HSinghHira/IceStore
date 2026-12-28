---
site: https://anubis.techaro.lol/
source: https://github.com/TecharoHQ/anubis
keywords: [ai scraper blocker, bot protection, proof of work, reverse proxy, crawler, Cloudflare]
variables:
  - name: SERVE_ROBOTS_TXT
    group: Bots
    default: "false"
    description: >-
      Set true to serve a robots.txt that disallows AI scrapers and every other
      crawler.
  - name: POLICY_FNAME
    group: Bots
    default: ""
    description: >-
      Path to your own bot policy file inside the container. Leave it empty for
      the default policy.
  - name: COOKIE_DOMAIN
    group: Cookies
    default: ""
    description: >-
      The domain for the pass cookie, like example.com, when Anubis protects
      several subdomains.
  - name: COOKIE_EXPIRATION_TIME
    group: Cookies
    default: "168h"
    description: >-
      How long a visitor stays let through before they see the check again.
  - name: ED25519_PRIVATE_KEY_HEX
    group: Cookies
    default: ""
    description: >-
      A 64-character hex key that signs passes. Leave it empty and Anubis makes a
      new one on each start
  - name: TARGET_HOST
    group: Target
    default: ""
    description: >-
      Overrides the Host header sent to the target app.
  - name: TARGET_INSECURE_SKIP_VERIFY
    group: Target
    default: "false"
    description: >-
      Set true when the target uses https with a self-signed certificate.
  - name: WEBMASTER_EMAIL
    group: Pages
    default: ""
    description: >-
      An email address shown on error pages.
  - name: FORCED_LANGUAGE
    group: Pages
    default: ""
    description: >-
      A two-letter language code, like de, to show the check in one language for
      everyone.
  - name: SLOG_LEVEL
    group: Logs
    default: "INFO"
    description: >-
      DEBUG, INFO, WARN or ERROR.
  - name: METRICS_BIND
    group: Logs
    default: ":9090"
    description: >-
      Address of the Prometheus metrics server inside the container.
---

# Anubis

Anubis sits in front of one of your web apps and asks every new visitor's browser to solve a small proof-of-work puzzle before it lets them through. People barely notice it, but the bots that scrape sites for AI training give up. Point it at the app you want to protect and send visitors to Anubis instead.

## Features

- Proof-of-work check that real browsers pass on their own
- Blocks known AI crawlers by name
- Bot policy rules you can change
- Optional robots.txt that disallows scrapers
- Prometheus metrics

## How to use

1. Set TARGET to the address of the app you want to protect.
2. Open http://[ZIMAOS-IP-ADDRESS]:8354 and you see the check, then the app.
3. Point your reverse proxy or tunnel at port 8354 instead of the app.

## Before you install

Before you install, set TARGET to the web address of the app you want to protect, like http://172.17.0.1 and the app port (172.17.0.1 is your ZimaOS box). Send visitors to port 8354 instead of the app's own port. Behind HTTPS, set COOKIE_SECURE to true.
