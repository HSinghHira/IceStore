---
site: https://opnform.com/
source: https://github.com/OpnForm/OpnForm
screenshots: [Form editor]
keywords: [forms, surveys, form builder, questionnaire, Typeform, Google Forms, Tally, Jotform]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: MAIL_MAILER
    group: Email
    default: "log"
    description: >-
      How to send email: smtp, or log to only write emails to the log.
  - name: MAIL_HOST
    group: Email
    default: ""
    description: >-
      SMTP server.
  - name: MAIL_PORT
    group: Email
    default: "587"
    description: >-
      SMTP port.
  - name: MAIL_USERNAME
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: MAIL_ENCRYPTION
    group: Email
    default: "tls"
    description: >-
      tls, ssl or leave it out.
  - name: MAIL_FROM_ADDRESS
    group: Email
    default: ""
    description: >-
      The sender of emails.
  - name: MAIL_FROM_NAME
    group: Email
    default: "OpnForm"
    description: >-
      The sender's name.
  - name: OPEN_AI_API_KEY
    group: Features
    default: ""
    description: >-
      OpenAI API key for AI form generation.
  - name: H_CAPTCHA_SITE_KEY
    group: Features
    default: ""
    description: >-
      hCaptcha site key for forms with a captcha.
  - name: H_CAPTCHA_SECRET_KEY
    group: Features
    default: ""
    description: >-
      hCaptcha secret key.
  - name: RE_CAPTCHA_SITE_KEY
    group: Features
    default: ""
    description: >-
      reCAPTCHA site key.
  - name: RE_CAPTCHA_SECRET_KEY
    group: Features
    default: ""
    description: >-
      reCAPTCHA secret key.
  - name: NUXT_PUBLIC_H_CAPTCHA_SITE_KEY
    group: Features
    default: ""
    description: >-
      hCaptcha site key again, for the web app.
  - name: NUXT_PUBLIC_RE_CAPTCHA_SITE_KEY
    group: Features
    default: ""
    description: >-
      reCAPTCHA site key again, for the web app.
  - name: TELEGRAM_BOT_ID
    group: Features
    default: ""
    description: >-
      Telegram bot id for Telegram notifications.
  - name: TELEGRAM_BOT_TOKEN
    group: Features
    default: ""
    description: >-
      Telegram bot token.
  - name: SHOW_OFFICIAL_TEMPLATES
    group: Features
    default: "true"
    description: >-
      Set to false to hide OpnForm's official form templates.
  - name: OPNFORM_TELEMETRY_DISABLED
    group: Server
    default: "false"
    description: >-
      Set to true to stop sending anonymous usage data to OpnForm.
  - name: JWT_TTL
    group: Server
    default: "1440"
    description: >-
      How long a sign-in lasts, in minutes.
  - name: TRUSTED_PROXIES
    group: Server
    default: ""
    description: >-
      Comma-separated IPs or networks of a reverse proxy in front of OpnForm.
  - name: PHP_MEMORY_LIMIT
    group: Server
    default: "1G"
    description: >-
      PHP memory limit.
  - name: PHP_UPLOAD_MAX_FILESIZE
    group: Server
    default: "64M"
    description: >-
      Largest file upload.
---

# OpnForm

OpnForm builds forms and surveys with a drag-and-drop editor. Add text, choices, dates, files, ratings, signatures and more, use logic to show or hide fields, and share each form with a link or embed it in your site. Answers land in a table you can filter and export, and can trigger emails, webhooks, Slack or Discord. The API, the web app, PostgreSQL and Redis are inside the app.

## Features

- Drag-and-drop form editor with many field types
- Conditional logic, pre-filled fields and hidden fields
- Share with a link or embed in a website
- Answers table with filters and CSV export
- Email, webhook, Slack and Discord notifications
- Workspaces, team members and templates

## How to use

1. Open OpnForm from your dashboard.
2. Create the admin account on the setup page.
3. Click Create Form, build it, then Publish and share the link.

## Before you install

OpnForm needs your ZimaOS address: set `PUBLIC_URL` to `http://[ZIMAOS-IP-ADDRESS]:7487` with your IP so the form links it gives you work for others. The setup page makes the admin account on your first visit; after that, people join by invite. Emails are only written to the log until you set the email variables. PostgreSQL and Redis run inside the app and keep everything in the data folder.
