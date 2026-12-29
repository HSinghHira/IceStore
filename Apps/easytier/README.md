---
site: https://easytier.cn/en/
source: https://github.com/EasyTier/EasyTier
screenshots: [Node info, Network setup]
keywords: [vpn, mesh vpn, wireguard, p2p, nat traversal, sd-wan, Tailscale, ZeroTier]
variables:
  - name: ADMIN_PASSWORD
    group: Login
    default: ""
    description: >-
      Password for admin on the first start. Blank makes one.
  - name: ET_CONFIG_SERVER_HOST
    group: Config server
    default: ""
    description: >-
      Address shown in the enroll command, e.g. udp://et.example.com:8397. Blank
      uses the address your browser used.
  - name: ET_CONFIG_SERVER_PROTOCOL
    group: Config server
    default: "udp"
    description: >-
      udp, tcp or ws. The published port is UDP, so change it in the app settings
      too.
  - name: ET_DISABLE_REGISTRATION
    group: Login
    default: "false"
    description: >-
      true stops new people from signing up on the console page.
  - name: ET_WEB_CONSOLE_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      trace, debug, info, warn or error.
---

# EasyTier Web Console

EasyTier is a decentralised mesh VPN written in Rust that links your devices across NAT with UDP, TCP, WireGuard and WebSocket. This app runs its web console and config server on your ZimaOS: sign in, then start EasyTier on each device with the config server address, and set up networks, addresses and subnet proxies for every device from the browser.

## Features

- Web console to manage every EasyTier node
- Nodes enroll with one config server address
- Create networks, set IPs, peers and subnet proxies
- See each node, its peers and its traffic
- Several user accounts with their own devices
- SQLite database, no extra services

## How to use

1. Open the app and sign in with the login from the CREDENTIALS box in the app log.
2. On each device run easytier-core -w udp://[ZIMAOS-IP-ADDRESS]:8397/admin (or pick the config server in the EasyTier app).
3. The devices show up in the console. Create a network and add them to it.
4. Change the admin password under the user menu.

## Before you install

Sign in as admin with the password from the CREDENTIALS box in the app log. Devices enroll at udp://[ZIMAOS-IP-ADDRESS]:8397/admin. Replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP address, or with a public address that forwards UDP port 8397 for devices outside your home.
