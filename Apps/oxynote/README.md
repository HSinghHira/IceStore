---
site: https://oxynote.io
source: https://github.com/oxynote/oxynote
keywords: [wiki, documentation, metrics, logs, technical docs]
screenshots: [Page with live logs and metrics, Chart editor, Draft review]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: OXYNOTE_SMTP_DSN
    group: Email (SMTP)
    default: ""
    description: >-
      Your mail server as one address, like
      smtp://user:password@mail.example.com:587?tls=starttls. Without it
      nothing is emailed, sign-up needs no email check and password reset
      is off.
  - name: OXYNOTE_EMAIL_FROM_ADDRESS
    group: Email (SMTP)
    default: ""
    description: >-
      The sender of Oxynote's emails, like Oxynote <team@example.com>.
      Needed together with OXYNOTE_SMTP_DSN.
  - name: OXYNOTE_MAX_ORGANIZATIONS
    group: Workspaces and accounts
    default: "1"
    description: >-
      How many workspaces can exist. 1 runs one workspace that only invited
      people can join. -1 removes the limit and lets people sign up.
  - name: OXYNOTE_MAX_ORGANIZATION_MEMBERS
    group: Workspaces and accounts
    default: "-1"
    description: >-
      How many members each workspace can have. -1 means no limit.
  - name: OXYNOTE_EMAIL_PASSWORD_LOGIN_DISABLED
    group: Workspaces and accounts
    default: "false"
    description: >-
      Set to true to remove email and password sign-in. Only do this with
      single sign-on or a social login set up.
  - name: OXYNOTE_SOCIAL_LOGIN_OIDC_ISSUER_URL
    group: Single sign-on (OIDC)
    default: ""
    description: >-
      Your identity provider's issuer, like
      https://auth.example.com/realms/team. The redirect URI to register is
      your OXYNOTE_PUBLIC_URL followed by
      /auth-realtime/api/auth/callback/oidc.
  - name: OXYNOTE_SOCIAL_LOGIN_OIDC_CLIENT_ID
    group: Single sign-on (OIDC)
    default: ""
    description: >-
      The client ID from your identity provider.
  - name: OXYNOTE_SOCIAL_LOGIN_OIDC_CLIENT_SECRET
    group: Single sign-on (OIDC)
    default: ""
    description: >-
      The client secret from your identity provider.
  - name: OXYNOTE_SOCIAL_LOGIN_OIDC_DISPLAY_NAME
    group: Single sign-on (OIDC)
    default: "SSO"
    description: >-
      The provider's name on the sign-in button.
  - name: OXYNOTE_SOCIAL_LOGIN_OIDC_SCOPES
    group: Single sign-on (OIDC)
    default: "openid email profile"
    description: >-
      The scopes to ask for, separated by spaces. openid and email are
      required.
  - name: OXYNOTE_SOCIAL_LOGIN_GITHUB_CLIENT_ID
    group: Social login
    default: ""
    description: >-
      Client ID of a GitHub OAuth app, for Log in with GitHub. Set the
      secret too.
  - name: OXYNOTE_SOCIAL_LOGIN_GITHUB_CLIENT_SECRET
    group: Social login
    default: ""
    description: >-
      Client secret of that GitHub OAuth app.
  - name: OXYNOTE_SOCIAL_LOGIN_GOOGLE_CLIENT_ID
    group: Social login
    default: ""
    description: >-
      Client ID for Log in with Google. Set the secret too.
  - name: OXYNOTE_SOCIAL_LOGIN_GOOGLE_CLIENT_SECRET
    group: Social login
    default: ""
    description: >-
      Client secret for Log in with Google.
  - name: OXYNOTE_AI_ASSISTANT_PROVIDER
    group: AI assistant
    default: ""
    description: >-
      Turns on the AI assistant: anthropic, openai, google, ollama or
      openrouter.
  - name: OXYNOTE_AI_ASSISTANT_API_KEY
    group: AI assistant
    default: ""
    description: >-
      The API key for that provider (not needed for Ollama).
  - name: OXYNOTE_AI_ASSISTANT_MODEL
    group: AI assistant
    default: ""
    description: >-
      The model to use. Empty uses the provider's default.
  - name: OXYNOTE_AI_ASSISTANT_BASE_URL
    group: AI assistant
    default: ""
    description: >-
      The provider's address, for Ollama or an OpenAI-style server, like
      http://192.168.1.20:11434.
  - name: OXYNOTE_CHANGE_DETECTION_URL
    group: Features
    default: ""
    description: >-
      Address of a changedetection.io app, to watch web pages from
      Oxynote. Set its API key too.
  - name: OXYNOTE_CHANGE_DETECTION_API_KEY
    group: Features
    default: ""
    description: >-
      The API key of that changedetection.io app.
  - name: OXYNOTE_MAX_DOCUMENT_HISTORY_ENTRIES
    group: Features
    default: ""
    description: >-
      How many past versions to keep for each page. Empty uses upstream's
      default.
  - name: OXYNOTE_DOCUMENT_HISTORY_RETENTION
    group: Features
    default: ""
    description: >-
      How long to keep past versions, as hours, like 2160h for 90 days.
  - name: OXYNOTE_DB_DSN
    group: Server
    default: ""
    description: >-
      An outside PostgreSQL database, like
      postgresql://user:password@host/db. Empty uses the one inside the
      app. Don't change it after pages are saved.
  - name: OXYNOTE_LOG_LEVEL
    group: Logs
    default: "WARN"
    description: >-
      How much the app logs: DEBUG, INFO, WARN or ERROR.
---

# Oxynote

Oxynote is a self-hosted workspace that puts live metric charts and logs inside the pages that explain them. Each chart or log block runs its own Prometheus, Loki or SQL query, and a change to a page goes through a draft, a diff and an approval, like a pull request. PostgreSQL and everything else Oxynote needs run inside the one app.

## Features

- Pages with live Prometheus, Loki and SQL charts and logs
- Drafts, diffs and reviews for every change
- Page variables, blocks, tags and full-text search
- Real-time editing together with your team
- MCP server and AI assistant for agents
- Optional email, single sign-on (OIDC) and GitHub or Slack apps

## How to use

1. Open `http://[ZIMAOS-IP-ADDRESS]:7272` and sign in as `admin@example.com` with the password `oxynote-admin-1234`.
2. Change the email, the password and the workspace name in the settings straight away.
3. Add your Prometheus, Loki or database as a data source and write your first page with a chart in it.

## Before you install

**You must set `OXYNOTE_PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7272`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7272`. Sign-in from other devices fails until it matches the address you open.

Every new Oxynote starts with the same first login, `admin@example.com` / `oxynote-admin-1234`, which the login page also shows. It is in the app's logs too, in the box marked CREDENTIALS. Change the email and password in the settings right after the first sign-in: until you do, anyone who can open the page can sign in.

Oxynote makes its own secrets on the first start and keeps them, with the database and uploaded images, in `/DATA/AppData/oxynote/data`. Back that folder up. Without email (`OXYNOTE_SMTP_DSN`), invitations are copied by hand and password reset is off. Email, single sign-on, the AI assistant and the other settings are in the Variables tab; add them in the app settings. The first start takes a minute or two.
