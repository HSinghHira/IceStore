---
site: https://fider.io
source: https://github.com/getfider/fider
screenshots: [Feedback board]
keywords: [feedback, feature requests, roadmap, voting, ideas, customer feedback, UserVoice, Canny, Featurebase]
services:
  - { name: Feedback portal, path: /, icon: globe }
  - { name: Mail inbox, path: /, icon: mail, port: 7657 }
variables:
  - name: SIGNUP_DISABLED
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true so nobody can make a new account (you invite people instead).
  - name: EMAIL_ALLOWLIST
    group: Sign-up and accounts
    default: ""
    description: >-
      Only these email addresses or domains can sign in, as a regular expression like @example\.com$.
  - name: EMAIL_BLOCKLIST
    group: Sign-up and accounts
    default: ""
    description: >-
      These email addresses or domains can't sign in, as a regular expression.
  - name: EMAIL_SMTP_HOST
    group: Email (SMTP)
    default: ""
    description: >-
      Your mail server. Blank sends every email to the built-in inbox on port 7657.
  - name: EMAIL_SMTP_PORT
    group: Email (SMTP)
    default: "587"
    description: >-
      Mail server port.
  - name: EMAIL_SMTP_USERNAME
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server user name.
  - name: EMAIL_SMTP_PASSWORD
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server password.
  - name: EMAIL_SMTP_ENABLE_STARTTLS
    group: Email (SMTP)
    default: "true"
    description: >-
      Set to false for a mail server without STARTTLS.
  - name: EMAIL_SMTP_ENABLE_IMPLICIT_TLS
    group: Email (SMTP)
    default: "false"
    description: >-
      Set to true for a mail server that wants TLS from the start (usually port 465).
  - name: EMAIL_MAILGUN_API
    group: Email (Mailgun)
    default: ""
    description: >-
      Mailgun API key, to send email with Mailgun instead of SMTP.
  - name: EMAIL_MAILGUN_DOMAIN
    group: Email (Mailgun)
    default: ""
    description: >-
      Mailgun sending domain.
  - name: EMAIL_MAILGUN_REGION
    group: Email (Mailgun)
    default: "US"
    description: >-
      US or EU.
  - name: OAUTH_GOOGLE_CLIENTID
    group: Sign in with Google, GitHub or Facebook
    default: ""
    description: >-
      Google OAuth client ID. Other OAuth providers can be added in the site settings.
  - name: OAUTH_GOOGLE_SECRET
    group: Sign in with Google, GitHub or Facebook
    default: ""
    description: >-
      Google OAuth client secret.
  - name: OAUTH_GITHUB_CLIENTID
    group: Sign in with Google, GitHub or Facebook
    default: ""
    description: >-
      GitHub OAuth app client ID.
  - name: OAUTH_GITHUB_SECRET
    group: Sign in with Google, GitHub or Facebook
    default: ""
    description: >-
      GitHub OAuth app client secret.
  - name: OAUTH_FACEBOOK_APPID
    group: Sign in with Google, GitHub or Facebook
    default: ""
    description: >-
      Facebook app ID.
  - name: OAUTH_FACEBOOK_SECRET
    group: Sign in with Google, GitHub or Facebook
    default: ""
    description: >-
      Facebook app secret.
  - name: LOCALE
    group: Server
    default: "en"
    description: >-
      Language of the site, like en, de, fr, es-ES or pt-BR.
  - name: JWT_SECRET
    group: Server
    default: ""
    description: >-
      Secret that signs sign-ins. Made on the first start and kept in /data/secrets.env; changing it signs everyone out.
  - name: ALLOW_PRIVATE_NETWORK_TARGETS
    group: Server
    default: "false"
    description: >-
      Set to true so webhooks and OAuth providers may be on your home network.
  - name: BLOB_STORAGE
    group: Server
    default: "sql"
    description: >-
      Where uploaded pictures go: sql (in the database), fs or s3.
  - name: MAINTENANCE
    group: Server
    default: "false"
    description: >-
      Set to true to show a maintenance page.
  - name: MAINTENANCE_MESSAGE
    group: Server
    default: ""
    description: >-
      Text on the maintenance page.
  - name: GOOGLE_ANALYTICS
    group: Features
    default: ""
    description: >-
      Google Analytics ID, to track visits.
  - name: POST_CREATION_WITH_TAGS_ENABLED
    group: Features
    default: "false"
    description: >-
      Set to true so people can pick tags when they post.
  - name: LOG_LEVEL
    group: Logs
    default: "INFO"
    description: >-
      DEBUG, INFO, WARN or ERROR.
---

# Fider

Fider gives your customers or team one place to post ideas and feature requests, vote on them and discuss them, so you see what matters most. You answer each post with a status like planned, started or completed, and voters get an email when it changes. PostgreSQL and a small mail inbox (Mailpit) run inside the same container.

## Features

- Posts, votes and comments
- Statuses and responses, with email notifications
- Tags, search and duplicate merging
- Sign-in with email links, Google, GitHub, Facebook or your own OAuth provider
- Private sites, custom CSS and your own logo
- Webhooks and a REST API

## How to use

1. Set BASE_URL to your ZimaOS IP before installing.
2. Open Fider and fill in your name, email and site name.
3. Click the confirmation link in the mail inbox on port 7657 (or in your own email once SMTP is set).

## Before you install

**You must set `BASE_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7656`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7656`. Fider puts this address in its sign-in emails.

Fider has no passwords: people sign in with a link sent by email (or with Google, GitHub, Facebook or your own OAuth provider). Until you add your own mail server (`EMAIL_SMTP_HOST`, `EMAIL_SMTP_PORT`, `EMAIL_SMTP_USERNAME`, `EMAIL_SMTP_PASSWORD`), every email goes to the built-in inbox at `http://[ZIMAOS-IP-ADDRESS]:7657`, so you can still make the admin account and sign in. Set `EMAIL_NOREPLY` to an address your mail server may send from. The first start takes about 2 minutes while the database is set up. The JWT secret and database password are made on the first start and kept in `/data/secrets.env`.
