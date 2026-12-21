---
screenshots: [Poll results, New poll, Voting]
site: https://rallly.co
keywords: [meeting polls, scheduling, polls, group planning, Doodle]
services:
  - { name: Rallly, path: /, icon: globe }
  - { name: Mail Viewer, path: /mail, icon: mail }
  - { name: Control Panel, path: /control-panel, icon: server }
variables:
  - name: SUPPORT_EMAIL
    group: Server
    default: "support@rallly.local"
    description: >-
      The contact email shown to people for help. Put your own email here.
  - name: RATE_LIMIT_ENABLED
    group: Server
    default: "true"
    description: >-
      Set to false to turn off the limits on how often one visitor can sign
      in or vote.
  - name: TRUSTED_PROXIES
    group: Server
    default: ""
    description: >-
      Addresses of the reverse proxies in front of Rallly, like
      172.17.0.0/16, so it sees each visitor's real address. Leave it out
      without a proxy.
  - name: REGISTRATION_ENABLED
    group: Sign-up and accounts
    default: "true"
    description: >-
      Set to false so no new accounts can be made. People who are already
      signed up can still sign in.
  - name: ALLOWED_EMAILS
    group: Sign-up and accounts
    default: ""
    description: >-
      Only these emails can sign up and sign in, separated by commas.
      Wildcards work, like *@example.com. Leave it out to allow everyone.
  - name: EMAIL_LOGIN_ENABLED
    group: Sign-up and accounts
    default: "true"
    description: >-
      Set to false to turn off sign-in by email code, so people can only
      sign in with Google, Microsoft or OpenID Connect.
  - name: SMTP_HOST
    group: Email (SMTP)
    default: ""
    description: >-
      Your mail server, like smtp.gmail.com. Leave it out to keep emails in
      the built-in mail viewer at /mail.
  - name: SMTP_PORT
    group: Email (SMTP)
    default: "587"
    description: >-
      The mail server port. 587 for STARTTLS, 465 for TLS (then set
      SMTP_SECURE to true).
  - name: SMTP_SECURE
    group: Email (SMTP)
    default: "false"
    description: >-
      Set to true for port 465 (TLS from the start). Keep false for 587.
  - name: SMTP_USER
    group: Email (SMTP)
    default: ""
    description: >-
      The mail server user name, if it needs one.
  - name: SMTP_PWD
    group: Email (SMTP)
    default: ""
    description: >-
      The mail server password, if it needs one.
  - name: SMTP_REJECT_UNAUTHORIZED
    group: Email (SMTP)
    default: "true"
    description: >-
      Set to false to accept a mail server with a self-signed certificate.
  - name: SMTP_TLS_SERVERNAME
    group: Email (SMTP)
    default: ""
    description: >-
      The name on the mail server's certificate, needed when SMTP_HOST is an
      IP address.
  - name: NOREPLY_EMAIL
    group: Email (SMTP)
    default: ""
    description: >-
      The sender address for every email. Leave it out to use SUPPORT_EMAIL.
  - name: NOREPLY_EMAIL_NAME
    group: Email (SMTP)
    default: "Rallly"
    description: >-
      The sender name for every email.
  - name: MP_UI_AUTH
    group: Mail viewer
    default: ""
    description: >-
      Your own mail viewer login, as user:password. Leave it out for admin
      and a password made on first start (in the CREDENTIALS box).
  - name: MP_MAX_MESSAGES
    group: Mail viewer
    default: "500"
    description: >-
      How many emails the mail viewer keeps before it deletes the oldest.
  - name: GOOGLE_CLIENT_ID
    group: Sign in with Google
    default: ""
    description: >-
      The client ID of your Google OAuth app. Turns on Google sign-in and
      calendar links.
  - name: GOOGLE_CLIENT_SECRET
    group: Sign in with Google
    default: ""
    description: >-
      The client secret of your Google OAuth app.
  - name: GOOGLE_LOGIN_ENABLED
    group: Sign in with Google
    default: "true"
    description: >-
      Set to false to use the Google app only for calendars and Meet, not
      for sign-in.
  - name: MICROSOFT_CLIENT_ID
    group: Sign in with Microsoft
    default: ""
    description: >-
      The client ID of your Microsoft app registration. Turns on Microsoft
      sign-in.
  - name: MICROSOFT_CLIENT_SECRET
    group: Sign in with Microsoft
    default: ""
    description: >-
      The client secret of your Microsoft app registration.
  - name: MICROSOFT_TENANT_ID
    group: Sign in with Microsoft
    default: "common"
    description: >-
      Your Microsoft tenant ID, to allow only your organization. common
      allows any account.
  - name: MICROSOFT_LOGIN_ENABLED
    group: Sign in with Microsoft
    default: "true"
    description: >-
      Set to false to use the Microsoft app only for Teams links, not for
      sign-in.
  - name: OIDC_DISCOVERY_URL
    group: Sign in with OpenID Connect
    default: ""
    description: >-
      Your provider's discovery address, ending in
      /.well-known/openid-configuration. Turns on OpenID Connect sign-in.
  - name: OIDC_CLIENT_ID
    group: Sign in with OpenID Connect
    default: ""
    description: >-
      The client ID from your provider.
  - name: OIDC_CLIENT_SECRET
    group: Sign in with OpenID Connect
    default: ""
    description: >-
      The client secret from your provider.
  - name: OIDC_NAME
    group: Sign in with OpenID Connect
    default: "OpenID Connect"
    description: >-
      The name on the sign-in button, like Authentik.
  - name: CONFERENCING_PROVIDERS
    group: Video calls
    default: ""
    description: >-
      Video call links to offer on polls, separated by commas, like
      google-meet,zoom. Each needs its own OAuth app set too.
  - name: ZOOM_CLIENT_ID
    group: Video calls
    default: ""
    description: >-
      The client ID of your Zoom OAuth app.
  - name: ZOOM_CLIENT_SECRET
    group: Video calls
    default: ""
    description: >-
      The client secret of your Zoom OAuth app.
  - name: S3_ENDPOINT
    group: Image uploads (S3)
    default: ""
    description: >-
      Address of S3 storage, like https://s3.us-east-1.amazonaws.com. Image
      uploads stay off until the bucket and keys are set.
  - name: S3_BUCKET_NAME
    group: Image uploads (S3)
    default: ""
    description: >-
      The bucket for uploads.
  - name: S3_REGION
    group: Image uploads (S3)
    default: ""
    description: >-
      The bucket's region, like us-east-1 (auto for Cloudflare R2).
  - name: S3_ACCESS_KEY_ID
    group: Image uploads (S3)
    default: ""
    description: >-
      Access key for the bucket.
  - name: S3_SECRET_ACCESS_KEY
    group: Image uploads (S3)
    default: ""
    description: >-
      Secret key for the bucket.
---

# Rallly

Rallly helps a group pick a date. Make a poll with a few times, share the link, and everyone marks when they can come. No account is needed to vote. PostgreSQL and a mail viewer are built in, in one container.

Rallly is free for one user (the person who makes polls). Teams with more users buy a license from Rallly; people who only vote never count.

## Features

- Polls with dates or exact times, across time zones
- Guests vote with just a name, no sign-up
- Comments, a final date pick and email updates
- Sign in with a code by email, or Google, Microsoft or your own OpenID Connect
- Built-in mail viewer at /mail when you have no mail server

## How to use

1. Set `PUBLIC_URL` to `http://[ZIMAOS-IP-ADDRESS]:7151` with your ZimaOS IP, and `INITIAL_ADMIN_EMAIL` to your email, before you install.
2. Open `http://[ZIMAOS-IP-ADDRESS]:7151` and sign in with your email.
3. Open `http://[ZIMAOS-IP-ADDRESS]:7151/mail`, log in with the mail viewer login from the app's logs, and copy the sign-in code.
4. Create a poll, add some times and share the link.
5. To manage settings, open `http://[ZIMAOS-IP-ADDRESS]:7151/control-panel` and claim admin rights.

## Before you install

**You must set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7151`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7151`. Rallly only works at exactly that address; until it is set, other devices see a page saying what to change. Set `INITIAL_ADMIN_EMAIL` to the email you will sign in with, so you can claim admin rights at `/control-panel`. Without a mail server, sign-in codes land in the built-in mail viewer at `/mail`; its login is in the app's logs, in the box marked CREDENTIALS. To send real emails, add `SMTP_HOST` and the other settings in the Variables tab, in the app settings. The first start takes about 3 minutes.
