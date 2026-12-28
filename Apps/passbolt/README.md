---
site: https://www.passbolt.com
source: https://github.com/passbolt/passbolt_api
screenshots: [Password workspace]
keywords: [password manager, team passwords, OpenPGP, Bitwarden, 1Password, LastPass, secrets, vault]
variables:
  - name: EMAIL_TRANSPORT_DEFAULT_HOST
    group: Email
    default: ""
    description: >-
      SMTP server for invitations and notifications.
  - name: EMAIL_TRANSPORT_DEFAULT_PORT
    group: Email
    default: ""
    description: >-
      SMTP port.
  - name: EMAIL_TRANSPORT_DEFAULT_USERNAME
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: EMAIL_TRANSPORT_DEFAULT_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: EMAIL_TRANSPORT_DEFAULT_TLS
    group: Email
    default: ""
    description: >-
      true uses STARTTLS for SMTP.
  - name: EMAIL_DEFAULT_FROM
    group: Email
    default: ""
    description: >-
      Sender address for Passbolt emails.
  - name: PASSBOLT_REGISTRATION_PUBLIC
    group: Accounts
    default: "false"
    description: >-
      true lets people sign up themselves.
  - name: PASSBOLT_KEY_EMAIL
    group: Server key
    default: ""
    description: >-
      Email on the server GPG key made on the first start.
  - name: PASSBOLT_SSL_FORCE
    group: Network
    default: ""
    description: >-
      true sends everyone to https. Blank follows APP_FULL_BASE_URL.
---

# Passbolt

Passbolt is a password manager made for teams. Every password is encrypted in your browser with OpenPGP before it reaches the server, and you share passwords and folders with people and groups with fine-grained permissions. It works through a browser extension for Chrome, Firefox, Edge and Brave, plus mobile and desktop apps, and keeps an activity log of who did what.

## Features

- End-to-end encryption with OpenPGP
- Share passwords and folders with users and groups
- Browser extension with autofill
- Mobile and desktop apps
- TOTP codes, tags and comments
- Import from KeePass, LastPass, 1Password and CSV

## How to use

1. Copy the admin sign-up link from the app's log (or admin-invite.txt in the data folder).
2. Open it, install the Passbolt browser extension, and choose your passphrase.
3. Add passwords and invite your team from the Users page.

## Before you install

Before you install, replace [ZIMAOS-IP-ADDRESS] in APP_FULL_BASE_URL with your ZimaOS IP address and set PASSBOLT_ADMIN_EMAIL to your email address. The first admin's sign-up link is printed in the app's log on the first start and saved as admin-invite.txt in the data folder. Back up the gpg folder with the data folder. Without the server key, Passbolt cannot be restored. Passbolt works over http on your home network. For use outside it, put an HTTPS reverse proxy or tunnel in front and set APP_FULL_BASE_URL to that https address.
