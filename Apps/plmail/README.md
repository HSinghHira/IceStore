---
site: https://karatektus.github.io/pl_mail/docs/
source: https://github.com/karatektus/pl_mail
keywords: [email, webmail, mail client, calendar, imap]
screenshots: [Inbox with calendar, Compose, Calendar, Dark theme]
services:
  - { name: Mail, path: /, icon: mail }
variables:
  - name: APP_PUBLIC_URL
    group: Address
    default: ""
    description: >-
      The address plMail is reached at, like https://mail.example.com.
      Blank means the one you confirm on the setup screen. Google and
      Microsoft send push notices to it.
  - name: TRUSTED_PROXIES
    group: Address
    default: 127.0.0.1,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16
    description: >-
      Reverse proxies plMail believes. Narrow it to your proxy's address
      once it works.
  - name: APP_DEFAULT_TIMEZONE
    group: Address
    default: "(your ZimaOS time zone)"
    description: >-
      The clock shown to people who haven't picked one in Settings.
  - name: GOOGLE_OAUTH_CLIENT_ID
    group: Gmail and Google Calendar
    default: ""
    description: >-
      The client ID of your Google Cloud OAuth app. Needed to add Gmail
      accounts.
  - name: GOOGLE_OAUTH_CLIENT_SECRET
    group: Gmail and Google Calendar
    default: ""
    description: >-
      The client secret of that Google OAuth app.
  - name: GMAIL_PUBSUB_TOPIC
    group: Gmail and Google Calendar
    default: ""
    description: >-
      Optional Pub/Sub topic (projects/<id>/topics/<name>) for instant Gmail
      delivery. Needs a public https address.
  - name: GMAIL_PUBSUB_VERIFICATION_TOKEN
    group: Gmail and Google Calendar
    default: ""
    description: >-
      The token the Pub/Sub push subscription sends, so plMail knows the
      notice is real.
  - name: MICROSOFT_OAUTH_CLIENT_ID
    group: Outlook and Microsoft 365
    default: ""
    description: >-
      The application (client) ID of your Microsoft Entra app. Needed to add
      Outlook accounts.
  - name: MICROSOFT_OAUTH_CLIENT_SECRET
    group: Outlook and Microsoft 365
    default: ""
    description: >-
      The client secret of that Microsoft app.
  - name: MICROSOFT_OAUTH_TENANT
    group: Outlook and Microsoft 365
    default: common
    description: >-
      common, organizations, consumers or your tenant ID. Must match the
      account types the app registration allows.
  - name: OIDC_ISSUER
    group: Single sign-on
    default: ""
    description: >-
      Your OpenID Connect provider's issuer URL (Authentik, Keycloak,
      Authelia). Must be https. You can also set this up under Admin, SSO.
  - name: OIDC_CLIENT_ID
    group: Single sign-on
    default: ""
    description: >-
      The client ID plMail has at the provider.
  - name: OIDC_CLIENT_SECRET
    group: Single sign-on
    default: ""
    description: >-
      The client secret plMail has at the provider.
  - name: OIDC_BUTTON_LABEL
    group: Single sign-on
    default: ""
    description: >-
      What the sign-in button calls the provider. Blank says "single
      sign-on".
  - name: OIDC_SCOPES
    group: Single sign-on
    default: openid email profile
    description: >-
      Scopes to ask the provider for, separated by spaces.
  - name: OIDC_AUTO_CREATE
    group: Single sign-on
    default: "false"
    description: >-
      Set to true to make an account for anyone the provider lets in.
  - name: OIDC_REQUIRE_VERIFIED_EMAIL
    group: Single sign-on
    default: "true"
    description: >-
      Link an existing account only when the provider says the email is
      verified.
  - name: OIDC_DISABLE_PASSWORD_LOGIN
    group: Single sign-on
    default: "false"
    description: >-
      Set to true to allow only single sign-on and hide the password form.
  - name: MAILER_DSN
    group: Other
    default: null://null
    description: >-
      A Symfony mailer DSN for system mail, like
      smtp://user:pass@smtp.example.com:587. Mail you write is sent through
      your own accounts and doesn't use this.
  - name: VAPID_SUBJECT
    group: Other
    default: mailto:admin@example.com
    description: >-
      The contact sent with browser and phone push notices. Put your own
      email here.
  - name: PUSH_ALLOWED_HOSTS
    group: Other
    default: ""
    description: >-
      Hosts on your network a push endpoint may point at (like an ntfy
      server on 192.168.1.10), separated by commas.
  - name: APP_FEEDBACK_TO
    group: Other
    default: feedback@pluetzner.de
    description: >-
      Where "Send feedback" in the What's new box mails to. Put your own
      address to collect feedback yourself.
  - name: APP_DB_LOG_LEVEL
    group: Other
    default: warning
    description: >-
      How much plMail writes to its admin log: debug, info, warning or
      error.
---

# plMail

plMail is a mail client you host yourself. It connects to the mailboxes you already have (IMAP, Gmail, Outlook), syncs them into your own database and gives them one inbox, one search box and one set of labels, with a calendar beside the mail. PostgreSQL is built in, so it is one container with nothing else to set up. It is not a mail server: it doesn't receive mail for your domain.

## Features

- IMAP, Gmail and Outlook side by side, with new mail pushed in as it arrives
- Fast full-text search with from:, subject:, label: and more
- Filters, labels and folders, with drag and drop
- Calendar with two-way sync to Google, Microsoft and CalDAV
- Attach from and save to Drive, OneDrive, Nextcloud, Immich, Paperless-ngx and WebDAV
- Optional AI helpers through Ollama or any OpenAI-compatible server
- Two-factor sign-in, OpenID Connect sign-in, 41 themes and phone apps

## How to use

1. Open plMail from your dashboard.
2. Go through the setup screen: make your account and confirm the address plMail is reached at.
3. Go to Settings, then Mail accounts, and add your IMAP mailbox.
4. For Gmail or Outlook, add the Google or Microsoft sign-in keys first (see the [handbook](https://karatektus.github.io/pl_mail/docs/)).

## Before you install

You can install it as it is: there is nothing to fill in. The encryption key, app secret and database password are made on first start and kept in `/DATA/AppData/plmail/data/secrets/generated.env`. Open `http://[ZIMAOS-IP-ADDRESS]:7263` and make your account on the setup screen; it also asks for the address plMail is reached at (put your https address there if you use a reverse proxy). Back up the whole `/DATA/AppData/plmail` folder: the secrets file unlocks the mail passwords stored in the database, and losing it means adding every mailbox again. Gmail and Outlook need sign-in keys from Google or Microsoft, added as the settings in the Variables tab. The first start takes about 2 minutes while the database is made.
