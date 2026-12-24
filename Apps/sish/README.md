---
site: https://docs.ssi.sh
source: https://github.com/antoniomika/sish
keywords: [tunnel, reverse tunnel, ssh, expose localhost, port forwarding, ngrok, Serveo, Cloudflare Tunnel]
services:
  - { name: HTTP tunnels, path: /, icon: globe }
variables:
  - name: SISH_AUTHENTICATION_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      A password people can use instead of a public key. Leave it out for
      keys only.
  - name: SISH_SERVICE_CONSOLE
    group: Tunnels
    default: "false"
    description: >-
      Set to true to give each tunnel a web console that shows its
      requests.
  - name: SISH_ADMIN_CONSOLE
    group: Admin console
    default: "false"
    description: >-
      Set to true to turn on the admin console at /_sish/console. Also set
      SISH_ADMIN_CONSOLE_TOKEN.
  - name: SISH_ADMIN_CONSOLE_TOKEN
    group: Admin console
    default: ""
    description: >-
      The token for the admin console. Open
      http://[ZIMAOS-IP-ADDRESS]:7510/_sish/console?x-authorization=<token>.
  - name: SISH_WHITELIST_IP
    group: Access
    default: ""
    description: >-
      Comma separated IPs or ranges that may use the tunnels. Leave it out
      to allow everyone.
---

# sish

sish is an open source tunnel server, like ngrok or Serveo, that needs nothing but SSH on the client. Run one ssh command on any computer and the web app on that computer gets a name on your domain, served through your ZimaOS.

## Features

- HTTP tunnels with a name you pick (`myapp.your-domain`)
- No client to install, only `ssh -R`
- Only people whose public key you add can make tunnels
- New keys work as soon as the file is saved
- WebSockets and long requests pass through

## How to use

1. Put your SSH public key (a `.pub` file) in `/DATA/AppData/sish/pubkeys` with the Files app.
2. On the computer with the web app, run `ssh -p 7511 -R myapp:80:localhost:8080 [ZIMAOS-IP-ADDRESS]`.
3. Open the address sish prints, like `http://myapp.192.168.1.20.nip.io:7510`.

## Before you install

**You must set `SISH_DOMAIN` first.** Tunnels get names under it, so it needs wildcard DNS: either your own domain with a `*.tunnels.example.com` record pointing at your server, or your ZimaOS IP with nip.io, like `192.168.1.20.nip.io`, which works on your home network with no setup. HTTP tunnels are served on port 7510 and clients connect over SSH on port 7511. Only public keys you put in `/DATA/AppData/sish/pubkeys` can make tunnels. This app serves plain HTTP; for HTTPS and the internet, put a reverse proxy with your domain in front of port 7510. Random TCP port tunnels are not published by this app. More settings are in the Variables tab and are added in the app settings.
