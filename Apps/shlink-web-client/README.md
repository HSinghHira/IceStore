---
site: https://shlink.io/
source: https://github.com/shlinkio/shlink-web-client
keywords: [shlink, url shortener, short links, web client, dashboard, qr codes]
variables:
  - name: SHLINK_SERVER_URL
    group: Server
    default: ""
    description: >-
      A Shlink server to show on start, like
      http://192.168.1.20:7435.
  - name: SHLINK_SERVER_API_KEY
    group: Server
    default: ""
    description: >-
      That server's API key.
  - name: SHLINK_SERVER_NAME
    group: Server
    default: ""
    description: >-
      A name for that server.
---

# Shlink Web Client

Shlink Web Client is the web page for Shlink, the self-hosted URL shortener. Make and edit short links, add tags, see visit stats on charts and maps and make QR codes, for one or several Shlink servers.

## Features

- Make and edit short links
- Tags and domains
- Visit charts and maps
- QR codes
- Several Shlink servers

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8125.
2. Add your Shlink server with its address and API key.
3. Make and manage short links.

## Before you install

Start the installation. It is ready in a second. You need a Shlink server and an API key (shlink api-key:generate). Servers you add are kept in your browser only.
