---
site: https://alexandrie-hub.fr/
source: https://github.com/Smaug6739/Alexandrie
screenshots: [Markdown editor, Documents, Command center, Overview]
keywords: [notes, markdown, knowledge base, wiki, note-taking, Notion, Obsidian]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: CONFIG_DISABLE_SIGNUP
    group: Sign-in
    default: "false"
    description: >-
      Set to true to stop new people from making accounts.
  - name: CONFIG_DISABLE_LANDING
    group: Sign-in
    default: "false"
    description: >-
      Set to true to skip the landing page and go straight to sign-in.
  - name: CONFIG_DISABLE_NATIVE_LOGIN
    group: Sign-in
    default: "false"
    description: >-
      Set to true to allow only OpenID Connect sign-in.
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Your mail server
  - name: SMTP_MAIL
    group: Email
    default: ""
    description: >-
      The user name (email) for your mail server.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      The password for your mail server.
  - name: SMTP_MAIL_FROM
    group: Email
    default: ""
    description: >-
      The sender address for Alexandrie emails.
  - name: MINIO_ENDPOINT
    group: Storage
    default: ""
    description: >-
      An S3 server (host:port) for file uploads and the CDN. Blank: no uploads.
  - name: MINIO_PUBLIC_URL
    group: Storage
    default: ""
    description: >-
      The address browsers use to reach that S3 server.
  - name: MINIO_ACCESSKEY
    group: Storage
    default: ""
    description: >-
      Your S3 access key.
  - name: MINIO_SECRETKEY
    group: Storage
    default: ""
    description: >-
      Your S3 secret key.
  - name: MINIO_BUCKET
    group: Storage
    default: "alexandrie"
    description: >-
      The S3 bucket to use.
  - name: MINIO_SECURE
    group: Storage
    default: "false"
    description: >-
      Set to true if your S3 server uses HTTPS.
---

# Alexandrie

Alexandrie is a Markdown note-taking app. Write notes with a live preview, sort them into workspaces and categories, search everything, share pages, and export to PDF. It has two-factor sign-in and works well on a phone too. MySQL runs inside this one app.

## Features

- Markdown editor with live preview and slash commands
- Workspaces, categories and nested documents
- Fast full-text search
- Share notes with other users or by public link
- Two-factor sign-in and sign-in with OpenID Connect
- Light and dark themes

## How to use

1. Open the app and make your account.
2. Make a workspace and a category.
3. Write your first note.

## Before you install

Set PUBLIC_URL to http://[ZIMAOS-IP-ADDRESS]:7825 with your ZimaOS IP before you install. File uploads need an S3 server (like MinIO); notes work without one.
