---
source: https://github.com/Bubka/2FAuth
keywords: [2fa, two factor, otp, totp, authenticator, one-time codes, mfa, Google Authenticator, Authy]
screenshots: [Accounts and codes, Dark theme]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: APP_KEY
    group: Security
    default: ""
    description: >-
      The encryption key. Empty uses the one made on the first
      start. Never change it after secrets are saved.
  - name: SITE_OWNER
    group: General
    default: "mail@example.com"
    description: >-
      Email shown as the site owner.
  - name: AUTHENTICATION_GUARD
    group: Sign-in
    default: "web-guard"
    description: >-
      reverse-proxy-guard lets a sign-in proxy (Authelia,
      Authentik) sign people in.
  - name: TRUSTED_PROXIES
    group: Sign-in
    default: ""
    description: >-
      Addresses of your reverse proxies, or * for any.
  - name: WEBAUTHN_ID
    group: Sign-in
    default: ""
    description: >-
      Domain for security keys. Empty uses the APP_URL host.
  - name: OPENID_AUTHORIZE_URL
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect authorize URL for SSO sign-in.
  - name: OPENID_TOKEN_URL
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect token URL.
  - name: OPENID_USERINFO_URL
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect user-info URL.
  - name: OPENID_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect client ID.
  - name: OPENID_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect client secret.
  - name: MAIL_MAILER
    group: Email
    default: "log"
    description: >-
      smtp to send email (password resets).
  - name: MAIL_HOST
    group: Email
    default: ""
    description: >-
      SMTP server.
  - name: MAIL_PORT
    group: Email
    default: ""
    description: >-
      SMTP port.
  - name: MAIL_USERNAME
    group: Email
    default: ""
    description: >-
      SMTP user.
  - name: MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: MAIL_ENCRYPTION
    group: Email
    default: ""
    description: >-
      tls or ssl.
  - name: MAIL_FROM_ADDRESS
    group: Email
    default: ""
    description: >-
      Sender address.
  - name: LOG_LEVEL
    group: Advanced
    default: "info"
    description: >-
      Log level: debug, info, notice, warning, error.
---

# 2FAuth

2FAuth keeps your two-factor (2FA) accounts in one place and shows their one-time codes (TOTP and HOTP) in any browser, on desktop or phone. Add accounts by scanning or uploading a QR code, sort them in groups, and import from Google Authenticator, Aegis or 2FAS. The secrets are encrypted in the database with a key made for your install.

## Features

- TOTP, HOTP and Steam codes
- Add accounts by QR code (camera or image) or by hand
- Groups, icons and search
- Import from Google Authenticator, Aegis, 2FAS and others
- Security keys (WebAuthn) and SSO sign-in
- Secrets encrypted with a per-install key

## How to use

1. Open the app and register. The first account becomes the admin.
2. Turn off registration in Settings, Administration.
3. Add your 2FA accounts by scanning their QR codes.

## Before you install

No default login: the first account you register becomes the admin, so register right after installing and then turn off registration.

Back up /DATA/AppData/2fauth: the key that unlocks your saved 2FA secrets is kept there.
