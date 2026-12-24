---
source: https://github.com/charmbracelet/wishlist
keywords: [ssh, ssh directory, bastion, jump host, terminal, servers, tui, Termius]
services:
  - { name: SSH (ssh -p 7610), path: /, icon: server }
---

# Charm Wishlist

Wishlist, from Charm, is an SSH directory. You SSH into it once and get a list of your servers in a terminal menu; pick one and Wishlist connects you to it. It has no web page: you use it from any SSH client. The list comes from a YAML file in the app folder.

## Features

- One SSH entry point for all your servers
- Terminal menu with names, descriptions and links
- Jump straight in with `ssh -t <name>`
- Forwards your SSH agent so your own keys work
- Optional discovery with Zeroconf, SRV records or Tailscale

## How to use

1. Run `ssh -p 7610 -A [ZIMAOS-IP-ADDRESS]` from a computer that has your SSH key loaded.
2. Pick a server from the list and press Enter.
3. Add your own servers to `.wishlist/config.yaml` in the app folder, then restart the app.

## Before you install

Wishlist has **no web page**: it is an SSH server on port 7610, and the dashboard's open button does nothing useful. The first start writes `/DATA/AppData/charm-wishlist/data/.wishlist/config.yaml` with one entry, this ZimaOS box (`172.17.0.1:22`, the host as seen from Docker); edit it with the Files app to add your servers (see upstream's [example config](https://github.com/charmbracelet/wishlist/blob/main/_example/config.yaml)) and restart the app. Wishlist cannot sign in with passwords: connect with `-A` so it forwards your SSH agent, or add the public half of `.wishlist/client_ed25519` (made on the first connection) to your servers' `authorized_keys`.
