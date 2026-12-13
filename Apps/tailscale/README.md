---
name: Tailscale
site: https://tailscale.com
source: https://github.com/tailscale/tailscale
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
      Set to true to make ZimaOS use your tailnet's DNS settings (MagicDNS
      names). Left false, ZimaOS keeps its own DNS.
  - name: TS_USERSPACE
    group: Network
    default: "false"
    description: >-
      Set to true to run without the tailscale0 network interface. Only use
      it if the app fails to start because the server has no /dev/net/tun;
      ZimaOS apps then can't be reached over the tailnet.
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
      Set to true so the web UI on port 7263 only shows the status and has no
      Log in button. Anyone on your home network can open that page.
---

# Tailscale

Tailscale puts your ZimaOS server on your own private network (a tailnet) with your phone, laptop and other devices, wherever they are. It is built on WireGuard, needs no open ports on your router, and you log in with Google, Microsoft, GitHub or another account. This app runs Tailscale on the server itself, so every app on it can be reached over the tailnet, with Tailscale's own web UI on port 7263.

## Features

- Open your dashboard and apps from anywhere, at the server's Tailscale address, without port forwarding
- End-to-end encrypted WireGuard connections, direct when possible and relayed when not
- MagicDNS names, so you can type the server's name instead of an IP
- Subnet router: reach the rest of your home network through the server
- Exit node: send your phone's or laptop's internet traffic home
- Free for personal use, with apps for Windows, macOS, Linux, iOS and Android

## How to use

1. Open Tailscale from your dashboard, or go to `http://[ZIMAOS-IP-ADDRESS]:7263`, and click **Log in**.
2. Sign in to your Tailscale account and approve this machine. The login link is also in the app's logs (`AuthURL`).
3. Install Tailscale on your phone or laptop and log in with the same account.
4. Open your dashboard at the server's Tailscale address (`http://100.x.y.z`), shown in the web UI and in the [Tailscale admin console](https://login.tailscale.com/admin/machines).
5. To change this machine's settings from the web UI, open it at `http://100.x.y.z:5252` from a device on your tailnet. Tailscale asks you to confirm it is you.

## Before you install

You need a free Tailscale account. Nothing has to be set before you install: leave `TS_AUTHKEY` blank and log in with the **Log in** button in the web UI, or paste an auth key from the admin console (Settings, Keys) to join without clicking. The app uses host networking and the server's `/dev/net/tun`, and makes a `tailscale0` network interface on the server, so ZimaOS and all its apps are reachable over the tailnet. Don't run it next to another Tailscale on the same server. To share your home network or use the server as an exit node, set `TS_ROUTES` or `TS_EXTRA_ARGS` (Variables tab) in the app settings, then approve them in the admin console. The page on port 7263 has no password of its own, so anyone on your home network can open it; set `TAILSCALE_WEB_READONLY=true` if that matters to you. More settings are in the Variables tab and are added in the app settings.
