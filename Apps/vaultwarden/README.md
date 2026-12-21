---
site: https://github.com/dani-garcia/vaultwarden
source: https://github.com/dani-garcia/vaultwarden
keywords: [password manager, passwords, bitwarden, vault, security, 1Password, LastPass, Bitwarden]
services:
  - { name: Web vault, path: /, icon: globe }
  - { name: Admin page, path: /admin, icon: server }
variables:
  - name: ADMIN_TOKEN
    group: Admin page
    default: ""
    description: >-
      A long password for the admin page at /admin. Leave it out to keep the admin page off. Upstream recommends an Argon2 hash made with "vaultwarden hash" in the app's terminal.
  - name: INVITATIONS_ALLOWED
    group: Sign-up and accounts
    default: "true"
    description: >-
      Set to false so organization owners can't invite new people while sign-up is off.
  - name: SIGNUPS_VERIFY
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true so new accounts must confirm their email before they can sign in. Needs email (SMTP).
  - name: SIGNUPS_DOMAINS_WHITELIST
    group: Sign-up and accounts
    default: ""
    description: >-
      Only let email addresses from these domains sign up, like example.com,example.net.
  - name: ORG_CREATION_USERS
    group: Sign-up and accounts
    default: ""
    description: >-
      Emails of the people who may create organizations, separated by commas, or none. Empty lets everyone.
  - name: EMERGENCY_ACCESS_ALLOWED
    group: Sign-up and accounts
    default: "true"
    description: >-
      Set to false to turn off emergency access.
  - name: SENDS_ALLOWED
    group: Sign-up and accounts
    default: "true"
    description: >-
      Set to false to turn off Bitwarden Send.
  - name: PASSWORD_HINTS_ALLOWED
    group: Sign-up and accounts
    default: "true"
    description: >-
      Set to false so people can't save a master password hint.
  - name: SMTP_HOST
    group: Email (SMTP)
    default: ""
    description: >-
      Your mail server, like smtp.gmail.com. Needed for invitations, email two-factor and verification.
  - name: SMTP_PORT
    group: Email (SMTP)
    default: "587"
    description: >-
      The mail server port.
  - name: SMTP_SECURITY
    group: Email (SMTP)
    default: "starttls"
    description: >-
      starttls, force_tls or off.
  - name: SMTP_FROM
    group: Email (SMTP)
    default: ""
    description: >-
      The address emails come from, like vaultwarden@example.com.
  - name: SMTP_FROM_NAME
    group: Email (SMTP)
    default: "Vaultwarden"
    description: >-
      The name emails come from.
  - name: SMTP_USERNAME
    group: Email (SMTP)
    default: ""
    description: >-
      The mail server user name.
  - name: SMTP_PASSWORD
    group: Email (SMTP)
    default: ""
    description: >-
      The mail server password.
  - name: PUSH_ENABLED
    group: Push notifications
    default: "false"
    description: >-
      Set to true for instant sync on phones through Bitwarden's push relay. Needs PUSH_INSTALLATION_ID and PUSH_INSTALLATION_KEY from https://bitwarden.com/host.
  - name: PUSH_INSTALLATION_ID
    group: Push notifications
    default: ""
    description: >-
      Your installation id from https://bitwarden.com/host.
  - name: PUSH_INSTALLATION_KEY
    group: Push notifications
    default: ""
    description: >-
      Your installation key from https://bitwarden.com/host.
  - name: SSO_ENABLED
    group: Single sign-on
    default: "false"
    description: >-
      Set to true to sign in with your OpenID Connect provider (Authentik, Pocket ID, Keycloak).
  - name: SSO_AUTHORITY
    group: Single sign-on
    default: ""
    description: >-
      Your provider's issuer address, like https://auth.example.com/application/o/vaultwarden/.
  - name: SSO_CLIENT_ID
    group: Single sign-on
    default: ""
    description: >-
      The client id from your provider.
  - name: SSO_CLIENT_SECRET
    group: Single sign-on
    default: ""
    description: >-
      The client secret from your provider.
  - name: SSO_ONLY
    group: Single sign-on
    default: "false"
    description: >-
      Set to true so everyone must sign in through single sign-on.
  - name: HIBP_API_KEY
    group: Features
    default: ""
    description: >-
      Your Have I Been Pwned API key, for the data breach report.
  - name: DISABLE_ICON_DOWNLOAD
    group: Features
    default: "false"
    description: >-
      Set to true so the server never fetches website icons.
  - name: LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      trace, debug, info, warn, error or off.
---

# Vaultwarden

Vaultwarden is a small, fast server for your passwords that speaks the Bitwarden API, so the official Bitwarden browser extensions, phone and desktop apps all work with it. It runs happily on a home server.

## Features

- Works with the official Bitwarden apps and browser extensions
- Organizations, collections and sharing with family
- Attachments, Bitwarden Send and emergency access
- Two-factor sign-in: authenticator apps, passkeys, YubiKey, Duo and email
- Admin page for users, invitations and settings
- Single sign-on with OpenID Connect

## How to use

1. Put Vaultwarden behind https first (a reverse proxy or a tunnel with your domain pointing at port 7283) and set `DOMAIN` to that address.
2. Open your https address and create your account.
3. In a Bitwarden app, pick "self-hosted" and type the same address.

## Before you install

**Vaultwarden needs https.** Browsers only allow the web vault's encryption on an https address, so `http://[ZIMAOS-IP-ADDRESS]:7283` shows an error. Point a reverse proxy or tunnel with your domain (Nginx Proxy Manager, Caddy, Cloudflare Tunnel, Tailscale) at port 7283 and set `DOMAIN` to that address, like `https://vault.example.com`. There is no default account: the first person to open the page creates one, so set `SIGNUPS_ALLOWED` to `false` once you and your family have accounts. The admin page at `/admin` stays off until you add `ADMIN_TOKEN`. Email, push notifications, single sign-on and the rest are in the Variables tab and are added in the app settings. Everything is kept in `/DATA/AppData/vaultwarden/data`; back it up. The app is ready a few seconds after it starts.
