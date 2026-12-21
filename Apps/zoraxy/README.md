---
source: https://github.com/tobychui/zoraxy
keywords: [reverse proxy, https, ssl, letsencrypt, Nginx Proxy Manager]
screenshots: [Status, Proxy rule settings, Statistics]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: FASTGEOIP
    group: General
    default: "false"
    description: >-
      Set true for faster country lookups (needs about 1 GB more
      memory).
  - name: AUTORENEW
    group: Certificates
    default: "86400"
    description: >-
      How often to check certificates for renewal, in seconds.
  - name: EARLYRENEW
    group: Certificates
    default: "30"
    description: >-
      Renew certificates this many days before they expire.
  - name: ENABLELOG
    group: General
    default: "true"
    description: >-
      Set false to only log to the container output.
  - name: ZEROTIER
    group: General
    default: "false"
    description: >-
      Set true for the ZeroTier global area network features.
  - name: NOAUTH
    group: Sign-in
    default: "false"
    description: >-
      Set true to turn off the management UI login (not
      recommended).
---

# Zoraxy

Zoraxy is a reverse proxy you set up from a web page. Point your domains at the apps on your ZimaOS, get free HTTPS certificates from Let's Encrypt automatically, and add access rules, basic auth, rate limits and redirects. It also has uptime checks, network tools and a web SSH client.

## Features

- Reverse proxy for any number of domains and subdomains
- Automatic Let's Encrypt certificates, with DNS challenges
- Access control by country or IP, basic auth and rate limits
- Redirects, virtual directories and a static web server
- Uptime monitor, statistics, network tools and web SSH

## How to use

1. Open Zoraxy and make the admin account.
2. On your router, forward port 443 to 7076 and port 80 to 7075 on your ZimaOS.
3. Add a proxy rule for your domain pointing at an app, like 192.168.1.20:6844, and turn on its certificate.

## Before you install

Make the admin account on your first visit, right after installing.

ZimaOS uses ports 80 and 443 itself, so Zoraxy's proxy listens on 7075 (http) and 7076 (https). Forward 80 and 443 on your router to those, so Let's Encrypt and your visitors reach Zoraxy.

Reach apps on the same ZimaOS by its IP and their port, or by host.docker.internal.
