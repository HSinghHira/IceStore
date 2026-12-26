---
site: https://chiefonboarding.com/
source: https://github.com/chiefonboarding/ChiefOnboarding
screenshots: [New hire portal, Preboarding page, Sequence]
keywords: [onboarding, employee onboarding, hr, new hire, offboarding, slack bot, BambooHR, Enboarder]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: CHIEFONBOARDING_NAME
    group: Server
    default: "ChiefOnboarding"
    description: >-
      The name shown in authenticator apps for two-factor sign-in.
  - name: EMAIL_HOST
    group: Email (SMTP)
    default: ""
    description: >-
      Your mail server, like smtp.gmail.com. Leave it out and no email is sent.
  - name: EMAIL_PORT
    group: Email (SMTP)
    default: "25"
    description: >-
      Your mail server's port, like 587.
  - name: EMAIL_HOST_USER
    group: Email (SMTP)
    default: ""
    description: >-
      User name for your mail server.
  - name: EMAIL_HOST_PASSWORD
    group: Email (SMTP)
    default: ""
    description: >-
      Password for your mail server.
  - name: EMAIL_USE_TLS
    group: Email (SMTP)
    default: "false"
    description: >-
      Set to true to use STARTTLS (port 587).
  - name: EMAIL_USE_SSL
    group: Email (SMTP)
    default: "false"
    description: >-
      Set to true to use SSL (port 465).
  - name: DEFAULT_FROM_EMAIL
    group: Email (SMTP)
    default: "example@example.com"
    description: >-
      The address emails come from.
  - name: MAILGUN_KEY
    group: Email (API)
    default: ""
    description: >-
      Mailgun API key, instead of SMTP. Also set MAILGUN_API_KEY and MAILGUN_DOMAIN.
  - name: POSTMARK_KEY
    group: Email (API)
    default: ""
    description: >-
      Postmark server token, instead of SMTP.
  - name: SENDGRID_KEY
    group: Email (API)
    default: ""
    description: >-
      SendGrid API key, instead of SMTP.
  - name: MAILJET_API_KEY
    group: Email (API)
    default: ""
    description: >-
      Mailjet API key, instead of SMTP. Also set MAILJET_SECRET_KEY.
  - name: MANDRILL_KEY
    group: Email (API)
    default: ""
    description: >-
      Mandrill API key, instead of SMTP.
  - name: SENDINBLUE_KEY
    group: Email (API)
    default: ""
    description: >-
      Brevo (Sendinblue) API key, instead of SMTP.
  - name: AWS_S3_ENDPOINT_URL
    group: File uploads (S3)
    default: "https://s3.eu-west-1.amazonaws.com"
    description: >-
      Address of your S3 storage, like a MinIO server on your network.
  - name: AWS_ACCESS_KEY_ID
    group: File uploads (S3)
    default: ""
    description: >-
      S3 access key. Uploads only work when the S3 settings are set.
  - name: AWS_SECRET_ACCESS_KEY
    group: File uploads (S3)
    default: ""
    description: >-
      S3 secret key.
  - name: AWS_STORAGE_BUCKET_NAME
    group: File uploads (S3)
    default: ""
    description: >-
      The S3 bucket for uploads.
  - name: AWS_REGION
    group: File uploads (S3)
    default: "eu-west-1"
    description: >-
      The S3 region.
  - name: SSO_PROVIDERS
    group: Sign-in
    default: "{}"
    description: >-
      Sign in with Google, OpenID Connect and other providers, written as upstream's docs show.
  - name: SLACK_APP_TOKEN
    group: Slack
    default: ""
    description: >-
      Slack app token, for the Slack bot.
  - name: SLACK_USE_SOCKET
    group: Slack
    default: "false"
    description: >-
      Set to true to connect the Slack bot over Socket Mode (no public address needed).
  - name: SLACK_BOT_TOKEN
    group: Slack
    default: ""
    description: >-
      Slack bot token, for the Slack bot.
  - name: TWILIO_FROM_NUMBER
    group: Text messages
    default: ""
    description: >-
      Twilio phone number to send texts from.
  - name: TWILIO_ACCOUNT_SID
    group: Text messages
    default: ""
    description: >-
      Twilio account SID.
  - name: TWILIO_AUTH_TOKEN
    group: Text messages
    default: ""
    description: >-
      Twilio auth token.
  - name: HTTP_INSECURE
    group: Server
    default: "True"
    description: >-
      Set to False when you open the app over https only (secure cookies).
  - name: SECRET_KEY
    group: Server
    default: ""
    description: >-
      Django secret key. Made on the first start and kept in /data/secrets.env; leave it out.
---

# ChiefOnboarding

ChiefOnboarding is an employee onboarding platform. HR and managers build sequences of to-dos, resources, introductions and appointments, and new hires get them on a portal or from a Slack bot, on the right day. It also handles preboarding pages before day one, admin tasks for the team and offboarding. PostgreSQL is inside the app.

## Features

- Sequences that send to-dos, resources and messages on set days
- Preboarding pages for new hires before their first day
- Courses and resources with quizzes
- Slack bot, email and text messages
- Admin tasks for HR, IT and managers
- Offboarding and hardware tracking
- Sign in with Google or OpenID Connect

## How to use

1. Open ChiefOnboarding from your dashboard.
2. On the setup page, enter your company name and make the first admin account.
3. Add a new hire and give them a sequence.

## Before you install

ChiefOnboarding has no default account: the setup page makes the first admin, so open it right after you install. PostgreSQL runs inside the app and keeps everything in the data folder. Uploading files needs S3 storage (Amazon S3, MinIO and others): add the AWS settings from the Variables tab in the app settings. Email, Slack and sign-in settings are there too. The image is amd64 only.
