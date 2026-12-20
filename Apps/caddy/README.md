---
site: https://caddyserver.com/
source: https://github.com/caddyserver/caddy
keywords: [web server, reverse proxy, https, ssl, tls, letsencrypt, Nginx, Traefik]
services:
  - { name: Web Site, path: /, icon: globe }
variables:
  - name: CADDY_ADMIN
    group: Server
    default: "localhost:2019"
    description: >-
      Where Caddy's admin API listens, used by caddy reload. Keep it on
      localhost.
---

# Caddy

Caddy is a web server that gets and renews HTTPS certificates for your domains by itself. Use it to host web sites from a folder, or as a reverse proxy that puts your other apps on their own https addresses (like `photos.example.com`). Everything is set in one short text file, the Caddyfile.

## Features

- Automatic HTTPS from Let's Encrypt and ZeroSSL, renewed by itself
- Reverse proxy with load balancing and health checks
- Static file server with directory listings and compression
- HTTP/2 and HTTP/3
- A simple Caddyfile, or a JSON config and an admin API

## How to use

1. Install Caddy and open `http://[ZIMAOS-IP-ADDRESS]:7178` to see the welcome page.
2. Edit the Caddyfile in `/DATA/AppData/caddy/config` with the Files app, then restart the app.
3. For https, point your domain at your public IP and forward ports 80 and 443 in your router to 7178 and 7179.

## Before you install

**Ports.** Caddy listens on 80 and 443 inside the container; ZimaOS publishes them as `7178` (http) and `7179` (https, tcp and udp), because ZimaOS itself uses port 80. For automatic certificates, Let's Encrypt must reach your domain on the standard ports: forward **port 80 → 7178** and **port 443 → 7179** in your router to this ZimaOS, and point your domain's DNS at your public IP.

**The Caddyfile.** On the first start IceStore writes a starter Caddyfile in `/DATA/AppData/caddy/config` that serves the files in `/DATA/AppData/caddy/site`, with commented examples for a domain and a reverse proxy. It is never overwritten. To reach another app on this ZimaOS, use its address and port (like `reverse_proxy 192.168.1.20:2283`). Certificates are kept in `/DATA/AppData/caddy/data`.
