---
source: https://github.com/Richy1989/keepIT
screenshots: [Notes, Edit a note, Dark theme]
keywords: [notes, checklists, Google Keep, reminders, sharing, to-do, Memos, Joplin]
variables:
  - name: App__PublicBaseUrl
    group: Network
    default: ""
    description: >-
      Your public address, like https://notes.example.com, for
      password-reset links.
  - name: Email__SmtpHost
    group: Email
    default: ""
    description: >-
      SMTP server for password-reset mail. Leave empty to run
      without mail.
  - name: Email__From
    group: Email
    default: ""
    description: >-
      The from address, like keepIT no-reply@example.com.
  - name: Email__SmtpUsername
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: Email__SmtpPassword
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: Email__SmtpPort
    group: Email
    default: "587"
    description: >-
      SMTP port. 587 for STARTTLS or 465.
  - name: Email__UseStartTls
    group: Email
    default: "true"
    description: >-
      true for STARTTLS on 587, false for TLS on 465.
  - name: POSTGRES_HOST
    group: Database
    default: ""
    description: >-
      A PostgreSQL server to use instead of the built-in SQLite.
  - name: POSTGRES_PASSWORD
    group: Database
    default: ""
    description: >-
      The PostgreSQL password.
---

# keepIT

keepIT is a self-hosted notes app in the style of Google Keep. Write notes and checklists, add pictures, labels and colours, pin and archive them, and set reminders. Share notes with other users and edit them together in real time, or share a public link with an optional password and expiry.

## Features

- Notes and checklists with pictures, labels and colours
- Real-time sharing between users
- Reminders
- Public links with password and expiry
- Pin, archive and search
- Works as an app on phones

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8705.
2. Register your account.
3. Write your first note, then share it with someone else on your server.

## Before you install

Make your own account first. Then set App__AllowRegistration to false if keepIT can be reached from outside your home. More settings are in the Variables tab; add them in the app settings.
