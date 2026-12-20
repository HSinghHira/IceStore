---
screenshots: [Builder, Documents]
site: https://rxresu.me
keywords: [resume, cv, resume builder, job search, career]
services:
  - { name: Reactive Resume, path: /, icon: globe }
variables:
  - name: FLAG_DISABLE_SIGNUPS
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true so no new accounts can be made. Make your own account
      first.
  - name: FLAG_ENABLE_GUEST_LOGIN
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true to show Continue as guest, so people can build a resume
      without an account.
  - name: FLAG_DISABLE_EMAIL_AUTH
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true to turn off email and password sign-in, so people sign in
      with Google, GitHub, LinkedIn or OpenID Connect only.
  - name: SMTP_HOST
    group: Email (SMTP)
    default: ""
    description: >-
      Your mail server, like smtp.gmail.com. Emails (password reset,
      verification) are sent only when SMTP_HOST, SMTP_USER, SMTP_PASS and
      SMTP_FROM are all set.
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
      Set to true for port 465 (TLS from the start). With false the server
      must support STARTTLS; plain unencrypted mail is refused.
  - name: SMTP_USER
    group: Email (SMTP)
    default: ""
    description: >-
      The mail server user name.
  - name: SMTP_PASS
    group: Email (SMTP)
    default: ""
    description: >-
      The mail server password.
  - name: SMTP_FROM
    group: Email (SMTP)
    default: ""
    description: >-
      The sender, like Reactive Resume <noreply@example.com>.
  - name: GOOGLE_CLIENT_ID
    group: Sign in with Google, GitHub or LinkedIn
    default: ""
    description: >-
      Client ID of your Google OAuth app. Set it with GOOGLE_CLIENT_SECRET
      to show Google sign-in. The callback is PUBLIC_URL plus
      /api/auth/callback/google.
  - name: GOOGLE_CLIENT_SECRET
    group: Sign in with Google, GitHub or LinkedIn
    default: ""
    description: >-
      Client secret of your Google OAuth app.
  - name: GITHUB_CLIENT_ID
    group: Sign in with Google, GitHub or LinkedIn
    default: ""
    description: >-
      Client ID of your GitHub OAuth app. Set it with GITHUB_CLIENT_SECRET
      to show GitHub sign-in.
  - name: GITHUB_CLIENT_SECRET
    group: Sign in with Google, GitHub or LinkedIn
    default: ""
    description: >-
      Client secret of your GitHub OAuth app.
  - name: LINKEDIN_CLIENT_ID
    group: Sign in with Google, GitHub or LinkedIn
    default: ""
    description: >-
      Client ID of your LinkedIn app. Set it with LINKEDIN_CLIENT_SECRET to
      show LinkedIn sign-in.
  - name: LINKEDIN_CLIENT_SECRET
    group: Sign in with Google, GitHub or LinkedIn
    default: ""
    description: >-
      Client secret of your LinkedIn app.
  - name: OAUTH_PROVIDER_NAME
    group: Sign in with OpenID Connect
    default: "Custom OAuth"
    description: >-
      The name on the sign-in button, like Authentik.
  - name: OAUTH_CLIENT_ID
    group: Sign in with OpenID Connect
    default: ""
    description: >-
      Client ID from your provider. The callback is PUBLIC_URL plus
      /api/auth/callback/custom.
  - name: OAUTH_CLIENT_SECRET
    group: Sign in with OpenID Connect
    default: ""
    description: >-
      Client secret from your provider.
  - name: OAUTH_DISCOVERY_URL
    group: Sign in with OpenID Connect
    default: ""
    description: >-
      Your provider's address ending in /.well-known/openid-configuration.
  - name: OAUTH_SCOPES
    group: Sign in with OpenID Connect
    default: "openid profile email"
    description: >-
      Scopes to ask for, separated by spaces.
  - name: AI_PROVIDER
    group: AI
    default: ""
    description: >-
      One AI provider for everyone, like openai, anthropic, gemini, ollama
      or openai-compatible. Leave it out so each person adds their own key.
  - name: AI_MODEL
    group: AI
    default: ""
    description: >-
      The model name, like gpt-5-mini. Needed with AI_PROVIDER.
  - name: AI_API_KEY
    group: AI
    default: ""
    description: >-
      The provider key. Not needed for Ollama.
  - name: AI_BASE_URL
    group: AI
    default: ""
    description: >-
      The provider address, needed for openai-compatible and Ollama, like
      http://192.168.1.20:11434. A home-network address also needs
      FLAG_ALLOW_UNSAFE_AI_BASE_URL set to true.
  - name: FLAG_ALLOW_UNSAFE_AI_BASE_URL
    group: AI
    default: "false"
    description: >-
      Set to true to allow AI addresses on your home network or with
      http://, like an Ollama server on your ZimaOS.
  - name: AI_REQUEST_TIMEOUT_MS
    group: AI
    default: "300000"
    description: >-
      How long one AI action may take, in milliseconds. Raise it for slow
      local models.
  - name: FLAG_DISABLE_IMAGE_PROCESSING
    group: Features
    default: "false"
    description: >-
      Set to true to keep uploaded pictures as they are instead of resizing
      them. Helps on slow boxes.
  - name: FLAG_DISABLE_API_RATE_LIMIT
    group: Features
    default: "false"
    description: >-
      Set to true to turn off the limits on sign-in, PDF export and AI
      requests.
  - name: ROOT_RESUME_ID
    group: Features
    default: ""
    description: >-
      Show one public resume on the home page. Use the ID from the address
      /builder/<id>.
  - name: S3_BUCKET
    group: Storage (S3)
    default: ""
    description: >-
      Store uploads in S3 storage instead of /data/uploads. Used when
      S3_BUCKET, S3_ACCESS_KEY_ID and S3_SECRET_ACCESS_KEY are all set.
  - name: S3_ACCESS_KEY_ID
    group: Storage (S3)
    default: ""
    description: >-
      Access key for the bucket.
  - name: S3_SECRET_ACCESS_KEY
    group: Storage (S3)
    default: ""
    description: >-
      Secret key for the bucket.
  - name: S3_ENDPOINT
    group: Storage (S3)
    default: ""
    description: >-
      Address of S3 storage other than AWS, like https://<account>.r2.cloudflarestorage.com.
  - name: S3_REGION
    group: Storage (S3)
    default: "us-east-1"
    description: >-
      The bucket's region.
  - name: S3_FORCE_PATH_STYLE
    group: Storage (S3)
    default: "false"
    description: >-
      Set to true for MinIO, Garage or SeaweedFS.
  - name: STORAGE_BACKEND
    group: Storage (S3)
    default: ""
    description: >-
      Set to local or s3 to choose where uploads go. Leave it out to use S3
      when its keys are set, else /data/uploads.
  - name: REDIS_URL
    group: Features
    default: ""
    description: >-
      Your own Redis, like redis://192.168.1.20:6379. Optional on one
      server; it shares rate limits and resumes AI replies.
---

# Reactive Resume

Reactive Resume is a resume builder that keeps your data on your own box. Fill in your details once, pick a template, see the page update as you type, and download a PDF or share a link. PostgreSQL is built in, in one container.

## Features

- Many templates, colors, fonts and layouts, with a live preview
- PDF export made by the app itself, no extra service
- Public share links, with an optional password
- Cover letters and a job application tracker
- Optional AI help with your own OpenAI, Anthropic, Gemini or Ollama key
- Sign in with email and password, Google, GitHub, LinkedIn or your own OpenID Connect

## How to use

1. Set `PUBLIC_URL` to `http://[ZIMAOS-IP-ADDRESS]:7152` with your ZimaOS IP before you install.
2. Open `http://[ZIMAOS-IP-ADDRESS]:7152` and choose Sign up.
3. Create your account with your email and a password.
4. Make a new resume, fill it in and pick a template.
5. Download a PDF, or share a link from Share.

## Before you install

**You must set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7152`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7152`. Sign-in only works at exactly that address; until it is set, other devices see a page saying what to change. Sign up needs no email, but without a mail server "forgot password" can't send a link, so keep your password safe or add `SMTP_HOST`, `SMTP_USER`, `SMTP_PASS` and `SMTP_FROM` in the app settings. After making your own account you can set `FLAG_DISABLE_SIGNUPS` to `true`. More settings (sign-in providers, AI, S3 storage) are in the Variables tab. The first start takes about 2 minutes.
