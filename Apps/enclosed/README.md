---
site: https://enclosed.cc
source: https://github.com/CorentinTh/enclosed
screenshots: [New note]
keywords: [secret sharing, encrypted notes, private notes, pastebin, file sharing, self-destructing messages, end-to-end encryption, PrivateBin, OneTimeSecret]
variables:
  - name: PUBLIC_IS_AUTHENTICATION_REQUIRED
    group: Sign-in
    default: "false"
    description: >-
      Set to true so only the people in AUTHENTICATION_USERS can make notes.
      Opening a note link never needs a sign-in.
  - name: AUTHENTICATION_USERS
    group: Sign-in
    default: ""
    description: >-
      The people who may sign in, as email:bcrypt-hash pairs split by commas.
      Make the value with the generator at
      https://docs.enclosed.cc/self-hosting/users-authentication-key-generator
  - name: AUTHENTICATION_JWT_SECRET
    group: Sign-in
    default: change-me
    description: >-
      The secret that signs sign-in sessions. If you turn sign-in on, set it
      to a long random text of your own.
  - name: AUTHENTICATION_JWT_DURATION_SECONDS
    group: Sign-in
    default: "604800"
    description: >-
      How long a sign-in lasts, in seconds. The default is one week.
  - name: PUBLIC_DEFAULT_NOTE_TTL_SECONDS
    group: Notes
    default: "3600"
    description: >-
      The expiry picked by default: 3600 (one hour), 86400 (one day),
      604800 (one week) or 2592000 (one month).
  - name: PUBLIC_DEFAULT_DELETE_NOTE_AFTER_READING
    group: Notes
    default: "false"
    description: >-
      Set to true so "Delete note after reading" is ticked by default.
  - name: PUBLIC_IS_SETTING_NO_EXPIRATION_ALLOWED
    group: Notes
    default: "true"
    description: >-
      Set to false so every note must expire.
  - name: PUBLIC_DEFAULT_NOTE_NO_EXPIRATION
    group: Notes
    default: "false"
    description: >-
      Set to true so "No expiration" is ticked by default.
  - name: NOTES_MAX_ENCRYPTED_PAYLOAD_LENGTH
    group: Notes
    default: "52428800"
    description: >-
      The biggest note, files included, in bytes after encryption. The default
      is 50 MB.
  - name: TASK_DELETE_EXPIRED_NOTES_CRON
    group: Notes
    default: 0 * * * *
    description: >-
      When expired notes are cleaned up, in cron form. The default is every
      hour.
---

# Enclosed

Enclosed lets you share a note or a file with someone through a link. Everything is encrypted in your browser before it is sent, so the server only ever keeps scrambled data it can't read. Notes can expire, delete themselves after one read, and have a password.

## Features

- End-to-end encryption in the browser; the key stays in the link
- Expiry times from one hour to one month, or never
- Self-destruct after the first read
- Optional password on each note
- File attachments
- Works with no account; sign-in can be turned on

## How to use

1. Open Enclosed from your dashboard.
2. Type your note, pick when it expires and press **Create note**.
3. Copy the link and send it. Whoever opens it sees the note.

## Before you install

Nothing needs to be set. Open Enclosed at `http://[ZIMAOS-IP-ADDRESS]:7340` so the links it makes have your ZimaOS IP in them and work on other devices. By default anyone who can reach the page can make notes; to limit that, add `PUBLIC_IS_AUTHENTICATION_REQUIRED=true`, `AUTHENTICATION_USERS` and your own `AUTHENTICATION_JWT_SECRET` in the app settings. Every other setting is optional and listed in the Variables tab; a setting you leave out keeps its default.
