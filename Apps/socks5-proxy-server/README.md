---
site: https://github.com/nskondratev/socks5-proxy-server
source: https://github.com/nskondratev/socks5-proxy-server
keywords: [SOCKS5, proxy, Telegram proxy, privacy, remote access, network]
variables:
  - name: REQUIRE_AUTH
    group: Security
    default: "1"
    description: >-
      1 allows only users with a password. 0 lets anyone use the proxy.
  - name: LOG_LEVEL
    group: Logging
    default: "INFO"
    description: >-
      DEBUG, INFO, WARN or ERROR.
---

# SOCKS5 Proxy Server

This is a lightweight SOCKS5 proxy server written in Node.js. Point a browser, Telegram or any app that supports SOCKS5 at it to send its traffic through your ZimaOS, for example to reach services on your home network from outside or to route one app through your home connection. Every user signs in with a name and password, and the server counts the data each user moves. An optional Telegram bot can manage users.

## Features

- SOCKS5 with user name and password sign-in
- Per-user traffic statistics
- Command-line scripts to add, remove and list users
- Works with browsers, Telegram and most apps
- Redis built in
- Tiny resource use

## How to use

1. Open the app logs and copy the user name and password from the CREDENTIALS box.
2. In your browser or app, set a SOCKS5 proxy with host [ZIMAOS-IP-ADDRESS], port 8449 and that user name and password.
3. To add more users, open a terminal for the app and run node scripts/create-user.js

## Before you install

The proxy has no web page. Apps connect with SOCKS5 to port 8449 of your ZimaOS, using the user name and password from the CREDENTIALS box in the app logs. Only open the port on your router if you want to use the proxy from outside, and keep REQUIRE_AUTH on.
