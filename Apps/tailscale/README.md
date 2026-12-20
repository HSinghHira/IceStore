---
name: Tailscale
site: https://tailscale.com
source: https://github.com/tailscale/tailscale
keywords: [vpn, wireguard, remote access, mesh network, private network]
screenshots: [Web UI login]
services:
  - { name: Web UI, path: /, icon: monitor }
variables:
  - name: TS_HOSTNAME
    group: Machine
    default: ""
    description: >-
      The name this server gets in your tailnet and in MagicDNS. Blank uses
      the ZimaOS host name.
  - name: TS_ROUTES
    group: Subnet router and exit node
    default: ""
    description: >-
      Home network ranges to share with your tailnet, like 192.168.1.0/24, so
      your devices can reach everything on your home network through this
      server. Approve the routes in the Tailscale admin console afterwards.
  - name: TS_EXTRA_ARGS
    group: Subnet router and exit node
    default: ""
    description: >-
      Extra options for tailscale up, separated by spaces. Use
      --advertise-exit-node to make this server an exit node (approve it in
      the admin console), --accept-routes to use other machines' subnet
      routes, or --ssh for Tailscale SSH.
  - name: TS_ACCEPT_DNS
    group: Network
    default: "false"
    description: >-
      Set to true to let Tailscale use your tailnet's DNS settings inside the
      app. It does not change the DNS that ZimaOS and its other apps use, so
      leave it false unless you know you need it.
  - name: TS_USERSPACE
    group: Network
    default: "false"
    description: >-
      Set to true to run without the tailscale0 network interface, for a
      server without /dev/net/tun (also remove that device in the app
      settings, or the app won't start). ZimaOS apps then can't be reached
      over the tailnet.
  - name: TS_TAILSCALED_EXTRA_ARGS
    group: Network
    default: ""
    description: >-
      Extra options for the tailscaled background service, like --port=41641
      to fix the WireGuard UDP port for a router port forward.
  - name: TS_AUTH_ONCE
    group: Login
    default: "true"
    description: >-
      With true, TS_AUTHKEY is only used when the server isn't logged in yet.
      Set to false to run tailscale up with your settings on every start.
  - name: TAILSCALE_WEB_READONLY
    group: Web UI
    default: "false"
    description: >-
      The page on port 7264 shows a Log in button only until the server is
      logged in, then only the status. Set to true to never show the button,
      and log in with TS_AUTHKEY or the login link in the app's logs instead.
---

# Tailscale

Tailscale puts your ZimaOS server on your own private network (a tailnet) with your phone, laptop and other devices, wherever they are. It is built on WireGuard, needs no open ports on your router, and you log in with Google, Microsoft, GitHub or another account. This app runs Tailscale on the server itself, so every app on it can be reached over the tailnet, with Tailscale's own web UI on port 7264.

## Features

- Open your dashboard and apps from anywhere, at the server's Tailscale address, without port forwarding
- End-to-end encrypted WireGuard connections, direct when possible and relayed when not
- MagicDNS names, so you can type the server's name instead of an IP
- Subnet router: reach the rest of your home network through the server
- Exit node: send your phone's or laptop's internet traffic home
- Free for personal use, with apps for Windows, macOS, Linux, iOS and Android

## How to use

1. Open Tailscale from your dashboard, or go to `http://[ZIMAOS-IP-ADDRESS]:7264`, and click **Log in**.
2. Sign in to your Tailscale account and approve this machine. The login link is also in the app's logs (`AuthURL`).
3. Install Tailscale on your phone or laptop and log in with the same account.
4. Open your dashboard at the server's Tailscale address (`http://100.x.y.z`), shown in the web UI and in the [Tailscale admin console](https://login.tailscale.com/admin/machines).
5. To change this machine's settings from the web UI, open it at `http://100.x.y.z:5252` from a device on your tailnet. Tailscale asks you to confirm it is you.

## Before you install

You need a free Tailscale account. Nothing has to be set before you install: leave `TS_AUTHKEY` blank and log in with the **Log in** button in the web UI, or paste an auth key from the admin console (Settings, Keys) to join without clicking. The app uses host networking and the server's `/dev/net/tun`, and makes a `tailscale0` network interface on the server, so ZimaOS and all its apps are reachable over the tailnet. Don't run it next to another Tailscale on the same server. To share your home network or use the server as an exit node, set `TS_ROUTES` or `TS_EXTRA_ARGS` (Variables tab) in the app settings, then approve them in the admin console. Docker already turns on IPv4 forwarding on the server, which these need; for IPv6 routes, IPv6 forwarding must be on too (`net.ipv6.conf.all.forwarding=1`); if the server gets its IPv6 address from your router, also set `net.ipv6.conf.<interface>.accept_ra=2` or it loses its IPv6 route. The page on port 7264 has no password of its own. It shows the **Log in** button only until the server is logged in, so log in right after you install it; after that it shows only the status, and settings are changed at `http://100.x.y.z:5252` behind Tailscale's own check. Set `TAILSCALE_WEB_READONLY=true` to never show the button. More settings are in the Variables tab and are added in the app settings.
