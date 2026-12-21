---
site: https://tracewayapp.com
source: https://github.com/tracewayapp/traceway
keywords: [observability, error tracking, logs, tracing, metrics, session replay, Sentry, Datadog]
screenshots: [Issues, Trace, Logs]
services:
  - { name: Web UI, path: /, icon: globe }
  - { name: Sign up, path: /register, icon: plus-circle }
variables:
  - name: APP_BASE_URL
    group: Server
    default: ""
    description: >-
      The address people and apps use to reach Traceway, like http://192.168.1.20:7270 or https://traceway.example.com. Used in setup snippets, emails and alert links. Blank uses the address in the browser.
  - name: JWT_SECRET
    group: Server
    default: ""
    description: >-
      Your own secret for signing logins, at least 32 characters. Made on first start when left out; changing it signs everyone out.
  - name: TRUSTED_PROXIES
    group: Server
    default: ""
    description: >-
      Addresses of reverse proxies in front of Traceway (like 172.17.0.0/16), so it sees each visitor's real address.
  - name: SQLITE_RETENTION_DAYS
    group: Data
    default: "30"
    description: >-
      How many days of errors, logs, traces and metrics to keep. 0 keeps everything.
  - name: SESSION_RECORDING_RETENTION_DAYS
    group: Data
    default: "30"
    description: >-
      How many days of session recordings to keep. 0 keeps everything.
  - name: LOG_RECORDS_MAX_ROWS
    group: Data
    default: ""
    description: >-
      Keep only about this many of the newest log lines. Blank means no limit.
  - name: SQLITE_CACHE_SIZE_MB
    group: Data
    default: "64"
    description: >-
      Telemetry database cache per connection, in MB. Traceway can use up to 8 times this. Raise it on a machine with lots of memory.
  - name: STORAGE_TYPE
    group: Data
    default: "local"
    description: >-
      Set to s3 to keep source maps and recordings in S3 or MinIO instead of the app folder.
  - name: S3_BUCKET
    group: Data
    default: ""
    description: >-
      The S3 bucket name, with STORAGE_TYPE=s3.
  - name: S3_REGION
    group: Data
    default: ""
    description: >-
      The S3 region, like us-east-1.
  - name: S3_ACCESS_KEY
    group: Data
    default: ""
    description: >-
      The S3 access key.
  - name: S3_SECRET_KEY
    group: Data
    default: ""
    description: >-
      The S3 secret key.
  - name: S3_ENDPOINT
    group: Data
    default: ""
    description: >-
      The address of an S3-compatible service like MinIO, like http://192.168.1.20:9000.
  - name: SMTP_ENABLED
    group: Email (SMTP)
    default: "false"
    description: >-
      Set to true to send emails, like password resets, invites and alerts.
  - name: SMTP_HOST
    group: Email (SMTP)
    default: ""
    description: >-
      Your mail server, like smtp.gmail.com.
  - name: SMTP_PORT
    group: Email (SMTP)
    default: ""
    description: >-
      Your mail server's port, like 587.
  - name: SMTP_USERNAME
    group: Email (SMTP)
    default: ""
    description: >-
      The user name for your mail server.
  - name: SMTP_PASSWORD
    group: Email (SMTP)
    default: ""
    description: >-
      The password for your mail server.
  - name: SMTP_FROM
    group: Email (SMTP)
    default: ""
    description: >-
      The address emails come from, like traceway@example.com.
  - name: DISABLE_PASSWORD_LOGIN
    group: Sign-in
    default: ""
    description: >-
      Set to true so people can only sign in with Google, GitHub or OIDC.
  - name: GOOGLE_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Your Google OAuth client ID, for Sign in with Google.
  - name: GOOGLE_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Your Google OAuth client secret.
  - name: GITHUB_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Your GitHub OAuth client ID, for Sign in with GitHub.
  - name: GITHUB_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Your GitHub OAuth client secret.
  - name: OIDC_DISCOVERY_URL
    group: Sign-in
    default: ""
    description: >-
      Your OIDC provider's discovery address (ending in /.well-known/openid-configuration), for Authentik, Pocket ID, Keycloak and others.
  - name: OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      The client ID from your OIDC provider.
  - name: OIDC_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      The client secret from your OIDC provider.
  - name: OIDC_DISPLAY_NAME
    group: Sign-in
    default: ""
    description: >-
      The name on the OIDC sign-in button.
---

# Traceway

Traceway is an observability platform built on OpenTelemetry. Point your apps at it and see their errors, logs, traces, metrics and real user sessions in one place, with alerts when something breaks. This is the single-container version, with everything kept in SQLite.

## Features

- Exceptions grouped into issues, with stack traces and source maps
- Logs, traces and metrics over plain OpenTelemetry (OTLP/HTTP)
- Real user monitoring with session replay for web apps
- AI and LLM call tracing
- Dashboards, alerts and on-call paging
- Works with any OpenTelemetry SDK, no Collector needed

## How to use

1. Open `http://[ZIMAOS-IP-ADDRESS]:7270/register` and make your account. The first account owns the instance.
2. Make an organization and a project, and copy the setup snippet it shows.
3. Point your app's OpenTelemetry exporter at `http://[ZIMAOS-IP-ADDRESS]:7270` with the project's token.

## Before you install

Nothing needs to be set first. Open `http://[ZIMAOS-IP-ADDRESS]:7270/register` right after the install and make your account, because only the first account can sign up. The app makes its own login signing secret on first start and keeps it in `/DATA/AppData/traceway/data/.jwt_secret`. Data is kept for 30 days by default. Email, sign-in with Google, GitHub or OIDC, S3 storage and retention are in the Variables tab and are added in the app settings. The app is ready about a minute after it starts.
