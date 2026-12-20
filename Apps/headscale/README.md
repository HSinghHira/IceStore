---
site: https://headscale.net/
source: https://github.com/juanfont/headscale
keywords: [vpn, tailscale, wireguard, mesh network, remote access, Tailscale]
screenshots: [Machines, Machine details, Access control, DNS]
services:
  - { name: Headplane, path: /admin/, icon: globe }
variables:
  - name: HEADSCALE_DNS_BASE_DOMAIN
    group: DNS
    default: "tailnet.home.arpa"
    description: >-
      The domain MagicDNS gives your devices (laptop.tailnet.home.arpa).
      It must not be part of HEADSCALE_SERVER_URL.
  - name: HEADSCALE_DNS_MAGIC_DNS
    group: DNS
    default: "true"
    description: >-
      Set to false to stop giving devices names under the base domain.
  - name: HEADSCALE_DNS_OVERRIDE_LOCAL_DNS
    group: DNS
    default: "true"
    description: >-
      Set to false so devices keep their own DNS servers instead of the
      ones set in Headplane's DNS page.
  - name: HEADSCALE_PREFIXES_V4
    group: Network
    default: "100.64.0.0/10"
    description: >-
      The IPv4 range devices get addresses from.
  - name: HEADSCALE_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      How much Headscale writes to the log: debug, info, warn or error.
  - name: HEADPLANE_SERVER__COOKIE_SECURE
    group: Dashboard
    default: "false"
    description: >-
      Set to true when you open Headplane through https (a reverse proxy);
      keep false for http://[ZIMAOS-IP-ADDRESS]:7026.
  - name: HEADPLANE_SERVER__BASE_URL
    group: Dashboard
    default: "http://[ZIMAOS-IP-ADDRESS]:7026"
    description: >-
      Headplane's own address. Only needed for single sign-on (OIDC); it
      follows HEADSCALE_SERVER_URL's host otherwise.
  - name: HEADPLANE_OIDC__ISSUER
    group: Single sign-on (OIDC)
    default: ""
    description: >-
      Your sign-in provider's issuer URL, like
      https://auth.example.com/application/o/headplane/. Set the client ID
      and secret too.
  - name: HEADPLANE_OIDC__CLIENT_ID
    group: Single sign-on (OIDC)
    default: ""
    description: >-
      The client ID from your sign-in provider.
  - name: HEADPLANE_OIDC__CLIENT_SECRET
    group: Single sign-on (OIDC)
    default: ""
    description: >-
      The client secret from your sign-in provider. The redirect address
      to register there is HEADPLANE_SERVER__BASE_URL plus
      /admin/oidc/callback.
---

# Headscale

Headscale is an open-source, self-hosted version of the Tailscale control server. Your phones, laptops and servers run the normal Tailscale apps and join a private network that you run yourself. This app comes with [Headplane](https://github.com/tale/headplane), a web dashboard for your devices, users, ACLs and DNS.

## Features

- Works with the official Tailscale apps (Linux, Windows, macOS, iOS, Android)
- One private network (tailnet) for all your devices, wherever they are
- Headplane dashboard for machines, users, pre-auth keys and routes
- ACL editor, MagicDNS, subnet routers and exit nodes
- Uses Tailscale's public relay (DERP) servers when devices can't connect directly

## How to use

1. In the app settings, set `HEADSCALE_SERVER_URL` to `http://[ZIMAOS-IP-ADDRESS]:7027` with your ZimaOS IP.
2. Open Headscale from your dashboard. Copy the API key from the app's logs (the CREDENTIALS box) and paste it to sign in.
3. Make a user under Users.
4. On a computer, run `tailscale up --login-server http://[ZIMAOS-IP-ADDRESS]:7027` and approve the machine in Headplane, or make a pre-auth key for that user and add `--auth-key <key>`.

## Before you install

Set `HEADSCALE_SERVER_URL` first: it is the address every Tailscale device logs in to, so it must be your ZimaOS IP (`http://192.168.1.20:7027`) or your own domain. Until it is set the app only shows a page saying so. Headplane is on port 7026 and Headscale on 7027. The API key you sign in with is in the CREDENTIALS box in the app's logs, and in `AppData/headscale/data/headplane/api_key` in the Files app.

Plain http works for computers on your home network (`tailscale up --login-server http://...`). The iPhone and Android apps, and devices away from home, need Headscale at an https address: point a reverse proxy or tunnel with your domain at port 7027, set `HEADSCALE_SERVER_URL=https://headscale.example.com`, and restart. Headscale keeps its settings in `AppData/headscale/data/headscale/config.yaml`; Headplane's DNS and settings pages edit that file, and any `HEADSCALE_<SECTION>_<KEY>` or `HEADPLANE_<SECTION>__<KEY>` variable overrides it. It is ready in under a minute.
