---
site: https://www.accent.reviews/
source: https://github.com/mirego/accent
screenshots: [Dashboard, Dark mode]
keywords: [translation, localization, i18n, l10n, translation management, gettext, Crowdin, Lokalise, Transifex]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: GITHUB_CLIENT_ID
    group: Sign in with GitHub
    default: ""
    description: >-
      GitHub OAuth app client ID.
  - name: GITHUB_CLIENT_SECRET
    group: Sign in with GitHub
    default: ""
    description: >-
      GitHub OAuth app client secret.
  - name: GITLAB_CLIENT_ID
    group: Sign in with GitLab
    default: ""
    description: >-
      GitLab application ID.
  - name: GITLAB_CLIENT_SECRET
    group: Sign in with GitLab
    default: ""
    description: >-
      GitLab application secret.
  - name: GOOGLE_API_CLIENT_ID
    group: Sign in with Google
    default: ""
    description: >-
      Google OAuth client ID.
  - name: GOOGLE_API_CLIENT_SECRET
    group: Sign in with Google
    default: ""
    description: >-
      Google OAuth client secret.
  - name: MICROSOFT_CLIENT_ID
    group: Sign in with Microsoft
    default: ""
    description: >-
      Microsoft Entra application ID.
  - name: MICROSOFT_CLIENT_SECRET
    group: Sign in with Microsoft
    default: ""
    description: >-
      Microsoft client secret.
  - name: MICROSOFT_TENANT_ID
    group: Sign in with Microsoft
    default: ""
    description: >-
      Your Microsoft tenant ID.
  - name: SLACK_CLIENT_ID
    group: Sign in with Slack
    default: ""
    description: >-
      Slack app client ID.
  - name: SLACK_CLIENT_SECRET
    group: Sign in with Slack
    default: ""
    description: >-
      Slack app client secret.
  - name: SLACK_TEAM_ID
    group: Sign in with Slack
    default: ""
    description: >-
      Only let people from this Slack workspace sign in.
  - name: DISCORD_CLIENT_ID
    group: Sign in with Discord
    default: ""
    description: >-
      Discord app client ID.
  - name: DISCORD_CLIENT_SECRET
    group: Sign in with Discord
    default: ""
    description: >-
      Discord app client secret.
  - name: OIDC_CLIENT_ID
    group: Sign in with OIDC
    default: ""
    description: >-
      OpenID Connect client ID.
  - name: OIDC_CLIENT_SECRET
    group: Sign in with OIDC
    default: ""
    description: >-
      OpenID Connect client secret.
  - name: OIDC_ISSUER
    group: Sign in with OIDC
    default: ""
    description: >-
      Issuer address, like https://auth.example.com/realms/main.
  - name: MAILER_FROM
    group: Email
    default: ""
    description: >-
      The address emails come from.
  - name: SMTP_ADDRESS
    group: Email
    default: ""
    description: >-
      Your SMTP server, like smtp.gmail.com.
  - name: SMTP_PORT
    group: Email
    default: ""
    description: >-
      SMTP port, like 587.
  - name: SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: SENDGRID_API_KEY
    group: Email
    default: ""
    description: >-
      Send email with SendGrid instead of SMTP.
  - name: MAILGUN_API_KEY
    group: Email
    default: ""
    description: >-
      Send email with Mailgun instead of SMTP.
  - name: MAILGUN_DOMAIN
    group: Email
    default: ""
    description: >-
      Your Mailgun sending domain.
  - name: RESTRICTED_PROJECT_CREATOR_EMAIL_DOMAIN
    group: Accounts
    default: ""
    description: >-
      Only people with an email at this domain can create projects.
  - name: LANGUAGE_TOOL_LANGUAGES
    group: Features
    default: ""
    description: >-
      Comma-separated language codes to spell-check with the bundled LanguageTool, like en,fr.
  - name: GITLAB_SITE_URL
    group: Sign in with GitLab
    default: "https://gitlab.com"
    description: >-
      Your GitLab server's address.
  - name: OIDC_SCOPE
    group: Sign in with OIDC
    default: "openid profile email"
    description: >-
      Scopes to ask for.
  - name: OIDC_UID_FIELD
    group: Sign in with OIDC
    default: "sub"
    description: >-
      The claim that identifies a user.
  - name: FORCE_SSL
    group: Server
    default: "false"
    description: >-
      Set to true when Accent is only opened over https.
  - name: DISABLE_CANONICAL_HOST_REDIRECT
    group: Server
    default: "true"
    description: >-
      Set to false to send every visit to the PUBLIC_URL address.
  - name: SECRET_KEY_BASE
    group: Server
    default: ""
    description: >-
      Session key. Made on the first start and kept in /data/secrets.env; leave it out.
---

# Accent

Accent is a translation management tool for developer teams. Upload your language files (JSON, YAML, gettext, Android, iOS strings and more), let translators review and fix every string in the web app, and sync the results back with the CLI or GitHub. It keeps a full history of every change and can fill in drafts with machine translation. PostgreSQL is inside the app.

## Features

- Many file formats: JSON, YAML, gettext, Android XML, iOS strings, Rails, Java properties and more
- Review workflow with conflicts, comments and history
- Command line tool and GitHub sync
- Machine translation with DeepL, Google and others
- In-place translation (JIPT) on your own site
- Sign in with GitHub, GitLab, Google, Microsoft, Slack, Discord or OIDC

## How to use

1. Open Accent from your dashboard.
2. Sign in with your email address.
3. Create a project, add a language and upload a file to translate.

## Before you install

Accent signs people in with only an email address until you set up GitHub, GitLab, Google, Microsoft, Slack, Discord or OIDC sign-in (their settings are in the Variables tab). Anyone who can open the app can sign in that way, so keep it on your home network, or turn on a sign-in provider and set `DUMMY_LOGIN_ENABLED=false`. PostgreSQL runs inside the app and keeps everything in the data folder. The image is amd64 only.
