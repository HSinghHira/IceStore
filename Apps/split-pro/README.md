---
source: https://github.com/oss-apps/split-pro
screenshots: [Balances]
keywords: [expense splitting, shared expenses, bills, group expenses, debts, budget, Splitwise, Tricount]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: DISABLE_EMAIL_SIGNUP
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true so new people cannot sign up by email; existing users still can.
  - name: INVITE_ONLY
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true so only invited people can join.
  - name: ENABLE_SENDING_INVITES
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true to send invite emails to friends you add.
  - name: ENABLE_USER_DISCOVERY
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true so everyone on this server shows up in the people picker. Only for private servers.
  - name: EMAIL_TLS_REJECT_UNAUTHORIZED
    group: Email (SMTP)
    default: "true"
    description: >-
      Set to false to accept a mail server with a self-signed certificate.
  - name: GOOGLE_CLIENT_ID
    group: Sign in with Google
    default: ""
    description: >-
      Google OAuth client id.
  - name: GOOGLE_CLIENT_SECRET
    group: Sign in with Google
    default: ""
    description: >-
      Google OAuth client secret.
  - name: AUTHENTIK_ID
    group: Sign in with Authentik
    default: ""
    description: >-
      Authentik client id.
  - name: AUTHENTIK_SECRET
    group: Sign in with Authentik
    default: ""
    description: >-
      Authentik client secret.
  - name: AUTHENTIK_ISSUER
    group: Sign in with Authentik
    default: ""
    description: >-
      Issuer with the app slug, like https://auth.example.com/application/o/splitpro.
  - name: KEYCLOAK_ID
    group: Sign in with Keycloak
    default: ""
    description: >-
      Keycloak client id.
  - name: KEYCLOAK_SECRET
    group: Sign in with Keycloak
    default: ""
    description: >-
      Keycloak client secret.
  - name: KEYCLOAK_ISSUER
    group: Sign in with Keycloak
    default: ""
    description: >-
      Issuer with the realm, like https://keycloak.example.com/realms/home.
  - name: OIDC_NAME
    group: Sign in with OIDC
    default: ""
    description: >-
      The button name, like Pocket ID.
  - name: OIDC_CLIENT_ID
    group: Sign in with OIDC
    default: ""
    description: >-
      OIDC client id.
  - name: OIDC_CLIENT_SECRET
    group: Sign in with OIDC
    default: ""
    description: >-
      OIDC client secret.
  - name: OIDC_WELL_KNOWN_URL
    group: Sign in with OIDC
    default: ""
    description: >-
      The provider's .well-known/openid-configuration address.
  - name: OIDC_ALLOW_DANGEROUS_EMAIL_LINKING
    group: Sign in with OIDC
    default: "false"
    description: >-
      Set to true to link an OIDC sign-in to an existing account with the same email.
  - name: OAUTH_AUTO_REDIRECT
    group: Sign in with OIDC
    default: "false"
    description: >-
      Set to true to go straight to the provider when it is the only way to sign in.
  - name: DEFAULT_HOMEPAGE
    group: Features
    default: "/home"
    description: >-
      The page / opens. Set /balances to skip the welcome page; browsers remember this redirect.
  - name: EXCLUDE_FUTURE_EXPENSES
    group: Features
    default: "false"
    description: >-
      Set to true to leave future-dated expenses out of balances.
  - name: RECURRENCE_TIME
    group: Features
    default: "00:00"
    description: >-
      The time of day (HH:mm) recurring expenses are added.
  - name: CURRENCY_RATE_PROVIDER
    group: Features
    default: "frankfurter"
    description: >-
      Where exchange rates come from: frankfurter, openexchangerates or nbp.
  - name: OPEN_EXCHANGE_RATES_APP_ID
    group: Features
    default: ""
    description: >-
      Your Open Exchange Rates app id, when you pick openexchangerates.
  - name: UPLOAD_MAX_FILE_SIZE_MB
    group: Features
    default: "10"
    description: >-
      The biggest receipt picture, in MB.
  - name: API_KEYS_MAX_PER_USER
    group: Features
    default: "10"
    description: >-
      How many API keys each user may make.
  - name: WEB_PUSH_EMAIL
    group: Push notifications
    default: ""
    description: >-
      Contact email for web push.
  - name: WEB_PUSH_PUBLIC_KEY
    group: Push notifications
    default: ""
    description: >-
      VAPID public key (npx web-push generate-vapid-keys).
  - name: WEB_PUSH_PRIVATE_KEY
    group: Push notifications
    default: ""
    description: >-
      VAPID private key.
  - name: GOCARDLESS_COUNTRY
    group: Bank import
    default: ""
    description: >-
      Country code for GoCardless bank import, like GB.
  - name: GOCARDLESS_SECRET_ID
    group: Bank import
    default: ""
    description: >-
      GoCardless secret id.
  - name: GOCARDLESS_SECRET_KEY
    group: Bank import
    default: ""
    description: >-
      GoCardless secret key.
  - name: PLAID_CLIENT_ID
    group: Bank import
    default: ""
    description: >-
      Plaid client id.
  - name: PLAID_SECRET
    group: Bank import
    default: ""
    description: >-
      Plaid secret.
  - name: PLAID_ENVIRONMENT
    group: Bank import
    default: "sandbox"
    description: >-
      Plaid environment: sandbox, development or production.
  - name: PLAID_COUNTRY_CODES
    group: Bank import
    default: ""
    description: >-
      Plaid country codes, like US,CA.
  - name: NEXTAUTH_SECRET
    group: Server
    default: ""
    description: >-
      Signs sign-in sessions. It is made on the first start and kept in secrets.env; only set it to use your own.
---

# SplitPro

SplitPro is a Splitwise alternative. Add expenses with friends or in groups, split them equally, by share, percentage or exact amount, see who owes whom in every currency and settle up. It works as an app on phones (PWA) with push notifications, and keeps receipts, recurring expenses and bank imports. PostgreSQL comes with the app.

## Features

- Expenses with friends and groups, many ways to split
- Balances in many currencies, with currency conversion
- Recurring expenses and receipt pictures
- Simplified debts and settle up
- Installable phone app with push notifications
- Bank transaction import (GoCardless, Plaid) and an API

## How to use

1. Set `NEXTAUTH_URL` and your SMTP settings (or a sign-in provider) before you install.
2. Open SplitPro from your dashboard and sign in with your email: you get a link and a code.
3. Add a friend or a group, then add an expense.

## Before you install

**You must set `NEXTAUTH_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7612`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7612`, or your https domain.

SplitPro has no passwords: people sign in with a link and code sent by email, or with Google, Authentik, Keycloak or any OIDC provider. **Set at least one**, or nobody can sign in: fill in `FROM_EMAIL` and the `EMAIL_SERVER_*` settings, or add a provider from the Variables tab. PostgreSQL runs inside the app; its password and the session secret are made on the first start and kept in the app folder. The first start takes a few minutes. More settings are in the Variables tab; add them in the app settings.
