---
site: https://github.com/rathole-org/rathole
source: https://github.com/rathole-org/rathole
keywords: [reverse proxy, tunnel, NAT traversal, frp, ngrok, port forwarding, self-hosted]
variables:
  - name: RATHOLE_TOKEN
    group: Tunnel
    default: ""
    description: >-
      Token for the services in a new server.toml. Blank makes one on the first
      start.
---

# rathole

rathole is a small, fast reverse tunnel written in Rust. Run this server on a machine people can reach, run the rathole client next to a service behind NAT or a firewall, and the service shows up on a public port of the server. It uses far less memory than frp, needs a token for every service, and can add Noise or TLS encryption. This app writes a ready server.toml with two services and a token made for this install.

## Features

- Exposes services behind NAT through one control port
- Very low memory use and high throughput
- Mandatory per-service tokens
- Optional Noise protocol or TLS encryption
- Hot reload of services when server.toml changes
- TCP and UDP services

## How to use

1. Open the app logs and copy the token from the CREDENTIALS box.
2. On the machine behind NAT, write a client.toml with remote_addr set to [ZIMAOS-IP-ADDRESS] and port 8431, a service named service1, the token and the local address to expose.
3. Run the rathole client with that file. service1 is now reachable on port 8432 of your ZimaOS.

## Before you install

rathole has no web page. Clients connect to the control port 8431 and each service is published on its own port (service1 on 8432 and service2 on 8433). The token for both services is in the CREDENTIALS box in the app logs and in /DATA/AppData/rathole/data/server.toml, which you can edit to add services.
