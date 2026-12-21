---
screenshots: [Public resources, Sites, Resource launcher, Users]
site: https://pangolin.net
keywords: [reverse proxy, tunnel, remote access, wireguard, sso, Cloudflare Tunnel, ngrok]
services:
  - { name: Local page, path: /, icon: globe }
variables:
  - name: GERBIL_ENDPOINT
    group: Domain and network
    default: ""
    description: >-
      Where Newt sites and clients send WireGuard traffic. Blank means
      PANGOLIN_DOMAIN. Set a DDNS name or your public IP if the dashboard
      domain goes through a proxy like Cloudflare.
  - name: LETSENCRYPT_CA_SERVER
    group: Domain and network
    default: "https://acme-v02.api.letsencrypt.org/directory"
    description: >-
      The Let's Encrypt server. Use https://acme-
      staging-v02.api.letsencrypt.org/directory to test your setup without
      using up the weekly limit.
  - name: BADGER_VERSION
    group: Domain and network
    default: "v1.8.0"
    description: >-
      The version of Badger, the Traefik plugin that checks sign-in in front
      of every app. Traefik downloads it on start.
  - name: DISABLE_SIGNUP_WITHOUT_INVITE
    group: Users
    default: "true"
    description: >-
      Set to false to let anyone make an account without an invite.
  - name: DISABLE_USER_CREATE_ORG
    group: Users
    default: "false"
    description: >-
      Set to true so only the server admin can make organizations.
  - name: REQUIRE_EMAIL_VERIFICATION
    group: Users
    default: "false"
    description: >-
      Set to true to make new users confirm their email. Needs the email
      settings below.
  - name: ALLOW_RAW_RESOURCES
    group: Users
    default: "true"
    description: >-
      Set to false to turn off raw TCP and UDP resources.
  - name: EMAIL_SMTP_HOST
    group: Email
    default: ""
    description: >-
      Your mail server, like smtp.gmail.com. Blank turns email (invites,
      codes, password resets) off.
  - name: EMAIL_SMTP_PORT
    group: Email
    default: "587"
    description: >-
      Your mail server's port.
  - name: EMAIL_SMTP_USER
    group: Email
    default: ""
    description: >-
      The user name for your mail server.
  - name: EMAIL_SMTP_PASS
    group: Email
    default: ""
    description: >-
      The password for your mail server.
  - name: EMAIL_NO_REPLY
    group: Email
    default: ""
    description: >-
      The address emails come from. Blank uses EMAIL_SMTP_USER.
  - name: PANGOLIN_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      How much Pangolin writes to the log: debug, info, warn or error.
  - name: GERBIL_LOG_LEVEL
    group: Logs
    default: "INFO"
    description: >-
      How much Gerbil writes to the log: DEBUG, INFO, WARN or ERROR.
  - name: TRAEFIK_LOG_LEVEL
    group: Logs
    default: "INFO"
    description: >-
      How much Traefik writes to the log: DEBUG, INFO, WARN or ERROR.
  - name: PANGOLIN_TELEMETRY
    group: Logs
    default: "true"
    description: >-
      Set to false to stop sending anonymous usage numbers to the Pangolin
      team.
  - name: PANGOLIN_MANAGE_CONFIG
    group: Advanced
    default: "true"
    description: >-
      Set to false to edit config/config.yml in the data folder by hand. The
      app then stops writing it on start, and the Users, Email and Pangolin
      log settings no longer apply.
---

# Pangolin

Pangolin is a reverse proxy and VPN replacement built on WireGuard. Put your apps on your own domain with automatic https, and choose who may open each one. Small Newt connectors bring in apps from other machines and networks without opening ports there. This is Pangolin in a single container: the Pangolin server, the Gerbil WireGuard edge and Traefik are inside, and the server secret and the setup token are made for you on first start. Pangolin needs your own domain and four ports forwarded on your router.

## Features

- Web apps on your own domain with automatic https certificates
- Sign-in in front of every app, with users, roles and rules
- Pin codes, passwords, share links and email codes for guests
- Newt sites: reach apps on other machines and networks with no open ports
- Clients that connect like a VPN, but only to what each user may use
- Sign-in with your own identity provider (OIDC)
- A log of who opened what and when
- Raw TCP and UDP resources, SSH and remote desktop

## How to use

1. Open Pangolin from your dashboard. It sends you to `https://pangolin.your-domain.com`.
2. The first time, go to `/auth/initial-setup` and enter the setup token from the app's logs.
3. Make an organization, add a site and run the Newt command it shows.
4. Add a resource, like `jellyfin.your-domain.com`, and choose who may open it.

## Before you install

**Pangolin only works on your own domain, reached from the internet.** You need a domain and a public IP at home (not behind CGNAT). In your DNS, point `pangolin.your-domain.com` and `*.your-domain.com` at your home's public IP. On your router, forward TCP 80 to port 7325 and TCP 443 to port 7326 of your ZimaOS, and UDP 7327 and UDP 7328 to the same ports. Then set `PANGOLIN_DOMAIN`, `BASE_DOMAIN` and `LETSENCRYPT_EMAIL` in the app settings. Until the domain is set, the app's local page (port 7324) explains these steps; afterwards it sends you to your dashboard. The setup token for the first admin account is in the app's logs, in the box marked CREDENTIALS. Gerbil uses the WireGuard module of the ZimaOS kernel. Every other setting is optional and listed in the Variables tab; add it in the app settings with your value. The first start takes about two minutes. Back up the whole data folder: it holds the database, the WireGuard key and the certificates.
