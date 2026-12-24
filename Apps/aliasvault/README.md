---
site: https://www.aliasvault.net
source: https://github.com/aliasvault/aliasvault
screenshots: [Credentials entry with alias]
keywords: [password manager, email alias, vault, passkeys, 2fa, Bitwarden, 1Password, SimpleLogin]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: PUBLIC_REGISTRATION_ENABLED
    group: Accounts
    default: "true"
    description: >-
      Set to false after you made your account, so nobody else can sign
      up.
  - name: IP_LOGGING_ENABLED
    group: Accounts
    default: "true"
    description: >-
      Set to false to stop keeping IP addresses in the sign-in logs.
  - name: SUPPORT_EMAIL
    group: Server
    default: ""
    description: >-
      Email address shown to your users for help.
  - name: PRIVATE_EMAIL_DOMAINS
    group: Email aliases
    default: ""
    description: >-
      Your own mail domains for aliases, comma separated, like
      example.com.
  - name: FORCE_HTTPS_REDIRECT
    group: Server
    default: "false"
    description: >-
      Set to true to send http visits to https.
---

# AliasVault

AliasVault keeps your passwords end-to-end encrypted and gives every account its own made-up identity and email alias, so websites never see your real address. This is AliasVault's own all-in-one image, with its database and web vault inside.

## Features

- End-to-end encrypted password vault
- Made-up identities and email aliases per site
- Two-factor codes (TOTP) and passkeys
- Browser extensions and phone apps
- Import from Bitwarden, 1Password, KeePass and others

## How to use

1. Open AliasVault from the your dashboard and accept the certificate warning.
2. Create your account and pick a strong master password.
3. Install the browser extension or phone app and point it at your server.

## Before you install

AliasVault only works over https, because browsers only allow its encryption on secure pages. It makes its own certificate, so open `https://[ZIMAOS-IP-ADDRESS]:7709` and accept the warning, or put it behind your own https reverse proxy. Your master password cannot be reset. Email aliases need a mail domain pointed at your server (port 25), which most home setups do not have; the password vault works without it.
