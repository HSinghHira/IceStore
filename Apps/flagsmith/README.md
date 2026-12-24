---
site: https://flagsmith.com
source: https://github.com/Flagsmith/flagsmith
screenshots: [Features]
keywords: [feature flags, feature toggles, remote config, a/b testing, rollout, LaunchDarkly, Unleash, ConfigCat]
services:
  - { name: Dashboard, path: /, icon: globe }
  - { name: API, path: /api/v1/, icon: code }
variables:
  - name: PREVENT_SIGNUP
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true so nobody can sign up without an invite.
  - name: ALLOW_REGISTRATION_WITHOUT_INVITE
    group: Sign-up and accounts
    default: "true"
    description: >-
      Set to false so only invited people can make an account.
  - name: RESTRICT_ORG_CREATE_TO_SUPERUSERS
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true so only admins can make new organisations.
  - name: PREVENT_EMAIL_PASSWORD
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true to allow only Google, GitHub or LDAP sign-in.
  - name: ENABLE_EMAIL_ACTIVATION
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true so new accounts must confirm their email (needs SMTP).
  - name: EMAIL_BACKEND
    group: Email (SMTP)
    default: ""
    description: >-
      Set to django.core.mail.backends.smtp.EmailBackend to send email
      over SMTP with the settings below.
  - name: EMAIL_HOST
    group: Email (SMTP)
    default: "localhost"
    description: >-
      Mail server.
  - name: EMAIL_PORT
    group: Email (SMTP)
    default: "587"
    description: >-
      Mail server port.
  - name: EMAIL_HOST_USER
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server user name.
  - name: EMAIL_HOST_PASSWORD
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server password.
  - name: EMAIL_USE_TLS
    group: Email (SMTP)
    default: "true"
    description: >-
      Set to false for a mail server without STARTTLS.
  - name: SENDER_EMAIL
    group: Email (SMTP)
    default: "noreply@flagsmith.com"
    description: >-
      The From address of emails.
  - name: GOOGLE_OAUTH_CLIENT_ID
    group: Sign in with Google or GitHub
    default: ""
    description: >-
      Google OAuth client id for "Sign in with Google".
  - name: GITHUB_CLIENT_ID
    group: Sign in with Google or GitHub
    default: ""
    description: >-
      GitHub OAuth app client id.
  - name: GITHUB_CLIENT_SECRET
    group: Sign in with Google or GitHub
    default: ""
    description: >-
      GitHub OAuth app client secret.
  - name: DISABLE_WEBHOOKS
    group: Features
    default: "false"
    description: >-
      Set to true to turn off outgoing webhooks.
  - name: DJANGO_SECRET_KEY
    group: Server
    default: ""
    description: >-
      Made on the first start. Changing it signs everyone out.
  - name: LOG_LEVEL
    group: Logs
    default: "WARNING"
    description: >-
      DEBUG, INFO, WARNING or ERROR.
---

# Flagsmith

Flagsmith lets you turn features of your apps on and off, roll them out to some users first and change settings without a new release. Your apps ask Flagsmith with one of its SDKs. PostgreSQL is built in, so it runs as one container.

## Features

- Feature flags and remote config values
- Environments (development, staging, production)
- Segments and percentage rollouts
- A/B tests and identities with traits
- SDKs for JavaScript, React, iOS, Android, Python, Go and more
- Audit log, webhooks and an API
- PostgreSQL built in

## How to use

1. Open Flagsmith and sign up. The first account makes your organisation.
2. Make a project and a feature flag.
3. Copy the environment key into your app's Flagsmith SDK, with `http://[ZIMAOS-IP-ADDRESS]:7462/api/v1/` as the API address.

## Before you install

Nothing needs to be set; change `localhost` in `PUBLIC_URL` to your ZimaOS IP so links in emails work. The first start takes about two minutes. Open `http://[ZIMAOS-IP-ADDRESS]:7462` and sign up; the first account makes the organisation. Add `PREVENT_SIGNUP=true` afterwards to stop others from signing up. PostgreSQL, its password and `DJANGO_SECRET_KEY` are set up inside the container. More settings are in the Variables tab and are added in the app settings.
