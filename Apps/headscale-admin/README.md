---
site: https://github.com/GoodiesHQ/headscale-admin
source: https://github.com/GoodiesHQ/headscale-admin
screenshots: [Users, Nodes, ACL builder, Settings]
keywords: [headscale admin, headscale, tailscale, vpn, wireguard, admin]
---

# Headscale Admin

Headscale Admin is a web page for managing a Headscale server, the open-source Tailscale control server. See and rename machines, manage users, routes, pre-auth keys and the ACL policy, without the command line.

## Features

- Machines, users and routes
- Pre-auth keys
- ACL policy editor
- Tags and expiry
- Runs in your browser with Headscale's API key

## How to use

1. Make an API key on your Headscale server: headscale apikeys create.
2. Open http://[ZIMAOS-IP-ADDRESS]:8292/admin.
3. Enter your Headscale address and the API key in Settings.

## Before you install

You need a running Headscale server and an API key from it. Open http://[ZIMAOS-IP-ADDRESS]:8292/admin and enter the Headscale address and key in Settings. Your Headscale must allow this page's address (CORS), or sit behind the same reverse proxy.
