---
site: https://heyform.net/
source: https://github.com/heyform/heyform
keywords: [forms, surveys, quizzes, form builder, Typeform, Google Forms, Tally]
screenshots: [Form editor]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: VERIFY_USER_EMAIL
    group: Accounts
    default: "false"
    description: >-
      Set to true to make new accounts confirm their email with a code. Needs the email settings.
  - name: APP_DISABLE_REGISTRATION
    group: Accounts
    default: "false"
    description: >-
      Set to true to stop new sign-ups after you have made your account.
  - name: OIDC_ISSUER
    group: Sign-in
    default: ""
    description: >-
      Your OpenID Connect provider's address
  - name: OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      The client ID from your OpenID Connect provider.
  - name: OIDC_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      The client secret from your OpenID Connect provider.
  - name: SMTP_FROM
    group: Email
    default: ""
    description: >-
      The sender for HeyForm emails, like HeyForm <forms@example.com>.
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Your mail server
  - name: SMTP_PORT
    group: Email
    default: "465"
    description: >-
      The mail server port.
  - name: SMTP_USER
    group: Email
    default: ""
    description: >-
      The user name for your mail server.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      The password for your mail server.
  - name: GOOGLE_LOGIN_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Google client ID
  - name: GOOGLE_LOGIN_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Google client secret.
  - name: AKISMET_KEY
    group: Spam
    default: ""
    description: >-
      An Akismet key to filter spam answers.
  - name: GOOGLE_RECAPTCHA_KEY
    group: Spam
    default: ""
    description: >-
      Google reCAPTCHA site key
  - name: GOOGLE_RECAPTCHA_SECRET
    group: Spam
    default: ""
    description: >-
      Google reCAPTCHA secret.
  - name: UNSPLASH_CLIENT_ID
    group: Integrations
    default: ""
    description: >-
      An Unsplash key
  - name: OPENAI_API_KEY
    group: AI
    default: ""
    description: >-
      Your OpenAI API key
  - name: OPENAI_BASE_URL
    group: AI
    default: ""
    description: >-
      Another OpenAI-compatible server
  - name: UPLOAD_FILE_TYPES
    group: Forms
    default: ""
    description: >-
      File types people may upload, like .jpg,.png,.pdf .
---

# HeyForm

HeyForm is an open source form builder. Make conversational forms, surveys, quizzes and polls with many question types, logic jumps and themes, share them with a link or embed them on a site, and see the answers in one place. MongoDB and Redis run inside this one app.

## Features

- Over 20 question types, from text to file upload and payment
- Logic jumps, hidden fields and URL parameters
- Themes and custom CSS
- Share with a link or embed on any site
- Answers in a table, CSV export and webhooks

## How to use

1. Open the app and sign up. Your account gets its own workspace.
2. Make a form, add questions and pick a theme.
3. Publish it and share the link.

## Before you install

Set PUBLIC_URL to http://[ZIMAOS-IP-ADDRESS]:7820 with your ZimaOS IP before you install. MongoDB 7 needs a processor with AVX on Intel and AMD machines; some small Celeron, Pentium and Atom chips don't have it.
