---
site: https://github.com/Elias02345/CloudGate
source: https://github.com/Elias02345/CloudGate
screenshots: [Dashboard, Hosts, Tunnels, Cloudflare accounts]
keywords: [Cloudflare Tunnel, playit.gg, CGNAT, remote access, reverse proxy, cloudflared, port forwarding]
variables:
  - name: CLOUDGATE_INITIAL_ADMIN_EMAIL
    group: Setup
    default: ""
    description: >-
      Email for the admin account made on first start.
  - name: CLOUDGATE_INITIAL_ADMIN_PASSWORD
    group: Setup
    default: ""
    description: >-
      Password for the admin account made on first start in place
      of the setup page.
---

# CloudGate

CloudGate puts the services on your server on the internet even when your connection has no public IP address or open ports, such as CGNAT, DS-Lite or mobile internet. It runs Cloudflare Tunnels and playit.gg tunnels from one web page. Enter a service's local address and the public name you want, and CloudGate makes the tunnel, the DNS record and the routing rule and keeps it running.

## Features

- Cloudflare Tunnels and playit.gg tunnels from one page
- Hosts with their DNS records made for you
- HTTP services and TCP or UDP game servers
- Health dashboard, audit log and backups
- Two-factor sign-in, API keys and an MCP server
- Keys and secrets made and encrypted for you

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8621 in your browser right after you install.
2. Create your admin account with your email and a password.
3. Add your Cloudflare account with an API token.
4. Click Add host, type the local address and the public name, and publish it.

## Before you install

The admin account page works only once and only for a short time after the first start. Open it right after you install, or restart the app. More settings are in the Variables tab; add them in the app settings.
