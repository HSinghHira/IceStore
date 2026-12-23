---
site: https://github.com/WisdomSky/Cloudflared-web
source: https://github.com/WisdomSky/Cloudflared-web
screenshots: [Tunnel token, Tunnel running]
keywords: [cloudflare, tunnel, cloudflared, remote access, reverse proxy, zero trust, port forwarding]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: PROTOCOL
    group: Tunnel
    default: "auto"
    description: >-
      auto, http2 or quic.
  - name: EDGE_IP_VERSION
    group: Tunnel
    default: "auto"
    description: >-
      auto, 4 or 6.
  - name: EDGE_BIND_ADDRESS
    group: Tunnel
    default: ""
    description: >-
      The local IP used to reach Cloudflare.
  - name: REGION
    group: Tunnel
    default: ""
    description: >-
      us routes through US data centers only.
  - name: RETRIES
    group: Tunnel
    default: "5"
    description: >-
      How many times to retry a failed connection.
  - name: GRACE_PERIOD
    group: Tunnel
    default: "30s"
    description: >-
      How long to wait for open requests when stopping.
  - name: METRICS_ENABLE
    group: Metrics
    default: "false"
    description: >-
      true starts the tunnel metrics server.
  - name: METRICS_PORT
    group: Metrics
    default: "60123"
    description: >-
      The port of the metrics server.
  - name: WEBUI_HOST
    group: Web
    default: "0.0.0.0"
    description: >-
      The address the page listens on.
---

# Cloudflared Web

Cloudflared Web is a small web page around cloudflared. Paste the token of a Cloudflare Tunnel, press start, and your apps are reachable through your domain without opening ports on your router.

## Features

- Paste a tunnel token and start
- Start and stop the tunnel with one button
- Starts again on its own after a restart
- Basic sign-in for the page
- Choose protocol, region and edge address
- Optional tunnel metrics

## How to use

1. Make a tunnel in the Cloudflare Zero Trust dashboard and copy its token.
2. Open Cloudflared Web from the your dashboard and sign in.
3. Paste the token and press start.

## Before you install

Type a password in `BASIC_AUTH_PASS` before you install; with it empty the page has no sign-in and anyone on your network could change your tunnel. Cloudflared Web uses the host network (port 7362) so the tunnel can reach every app on your ZimaOS. You need a free Cloudflare account and a domain.
