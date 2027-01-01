---
screenshots: [Peers, Add a peer]
site: https://netbird.io/
keywords: [vpn, mesh vpn, wireguard, zero trust, remote access, private network, Tailscale, ZeroTier]
services:
  - { name: Dashboard, path: /, icon: globe }
variables:
  - name: NETBIRD_LOG_LEVEL
    group: Server
    default: info
    description: >-
      How much the server writes to the log: debug, info, warn or error.
  - name: NETBIRD_STUN_PORT
    group: Server
    default: "8776"
    description: >-
      The UDP port NetBird tells devices to use for STUN. Change it only
      together with the published UDP port in the app settings, and use the
      same number for both.
  - name: NETBIRD_TRUSTED_PROXIES
    group: Server
    default: ""
    description: >-
      The addresses of your reverse proxies, as IPs or ranges separated by
      commas, like 172.17.0.1/32. NetBird then takes the visitor's real IP
      from them for its logs and rate limits.
  - name: NETBIRD_DISABLE_LOCAL_AUTH
    group: Sign-in
    default: "false"
    description: >-
      Set to true to turn off NetBird's built-in user accounts, once you have
      added your own identity provider under Settings, Identity Providers.
  - name: NB_AUTH_SECRET
    group: Keys
    default: ""
    description: >-
      Your own relay secret. Leave it out: each install makes its own on
      first start and keeps it in icestore-secrets.env in the data folder.
  - name: NB_STORE_ENCRYPTION_KEY
    group: Keys
    default: ""
    description: >-
      Your own database encryption key (32 bytes, base64). Leave it out:
      each install makes its own on first start. Never change it afterwards,
      or NetBird can't read its data.
---

# NetBird

NetBird connects your computers, phones and servers into one private network over WireGuard, wherever they are, without opening ports on your router. This is the whole self-hosted NetBird in one container: the management server, signal, relay, STUN, the built-in sign-in and the web dashboard, behind one port.

## Features

- Peer-to-peer WireGuard tunnels, with a relay when a direct path is blocked
- Web dashboard for peers, users, groups and setup keys
- Access control policies, so each group reaches only what it should
- Network routes and DNS, to reach whole home networks and services
- Built-in user accounts, or sign in with your own identity provider
- Apps for Windows, macOS, Linux, Android and iOS

## How to use

1. Point a reverse proxy with your domain and HTTPS at port 8775 and set `PUBLIC_URL` to that address, like `https://netbird.example.com`.
2. Open that address and make the admin account on the first visit.
3. In the dashboard, go to Setup Keys and make a key, or use Add Peer.
4. Install the NetBird app on a device and connect it with your address and the key (`netbird up --management-url https://netbird.example.com --setup-key <key>`).
5. Add more devices the same way. They can now reach each other by their NetBird IPs.

## Before you install

**You must set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:8775`. Devices remember this address, so pick it before you connect them.

- **With a domain (recommended):** point a reverse proxy with HTTPS at port 8775 and set `PUBLIC_URL=https://netbird.example.com`. Browsers only allow the dashboard's sign-in on https, so this is the way to use the dashboard from anywhere. The proxy must pass gRPC (HTTP/2) through: in Caddy a plain `reverse_proxy` with an `h2c://` upstream for `Content-Type application/grpc*` works, and NetBird's [reverse proxy guide](https://docs.netbird.io/selfhosted/reverse-proxy) has Nginx, Nginx Proxy Manager and Traefik examples.
- **Home network only:** replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:8775`. The NetBird apps connect over plain http, but the dashboard first shows a note: to sign in on plain http, Chrome or Edge need the `chrome://flags/#unsafely-treat-insecure-origin-as-secure` flag for that address.

Open UDP port 8776 on your router if devices outside your home should find direct paths; otherwise they use the relay. Each install makes its own relay secret and encryption keys on first start and keeps them in the data folder, so back that folder up. The first start takes under a minute. More settings are in the Variables tab and are added in the app settings.
