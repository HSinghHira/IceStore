---
site: https://cypht.org/
source: https://github.com/cypht-org/cypht
keywords: [webmail, email, mail client, imap, inbox, Gmail]
screenshots: [Everything view, Reading a message, Compose]
services:
  - { name: Webmail, path: /, icon: monitor }
variables:
  - name: ADMIN_USERS
    group: Accounts
    default: "admin"
    description: >-
      Accounts that may add and remove other accounts, comma separated.
  - name: DEFAULT_LANGUAGE
    group: General
    default: "en"
    description: >-
      The language of the sign-in page and new accounts, like de or fr.
  - name: DEFAULT_SETTING_TIMEZONE
    group: General
    default: "UTC"
    description: >-
      The time zone new accounts start with, like Europe/Berlin.
  - name: DEFAULT_SETTING_THEME
    group: General
    default: "default"
    description: >-
      The theme new accounts start with.
  - name: ALWAYS_MOBILE_UI
    group: General
    default: "false"
    description: >-
      Always show the phone layout.
  - name: ALLOW_EXTERNAL_IMAGE_SOURCES
    group: Privacy
    default: "false"
    description: >-
      Show pictures from the internet in mail. Off by default, because they
      can tell the sender you read it.
  - name: ALLOW_LONG_SESSION
    group: Sign-in
    default: "false"
    description: >-
      Show a "keep me signed in" box on the sign-in page.
  - name: LONG_SESSION_LIFETIME
    group: Sign-in
    default: "30"
    description: >-
      Days a "keep me signed in" sign-in lasts.
  - name: APP_2FA_SECRET
    group: Sign-in
    default: ""
    description: >-
      Turns on two-step sign-in (TOTP) when set to a long random text.
  - name: DEFAULT_SMTP_SERVER
    group: Mail servers
    default: ""
    description: >-
      An SMTP server every new account gets, like smtp.example.com.
  - name: DEFAULT_SMTP_PORT
    group: Mail servers
    default: ""
    description: >-
      Its port, like 587.
  - name: DEFAULT_SMTP_TLS
    group: Mail servers
    default: ""
    description: >-
      Set true to use TLS with it.
  - name: ALLOW_INTERNAL_SERVERS
    group: Mail servers
    default: "false"
    description: >-
      Allow mail servers on your own network (like 192.168.x.x). Turn on for
      a mail server at home.
  - name: GMAIL_CLIENT_ID
    group: Sign in with Google
    default: ""
    description: >-
      A Google OAuth client ID, so Gmail accounts can be added with Google
      sign-in instead of an app password.
  - name: GMAIL_CLIENT_SECRET
    group: Sign in with Google
    default: ""
    description: >-
      Its client secret.
  - name: GMAIL_CLIENT_URI
    group: Sign in with Google
    default: ""
    description: >-
      Your Cypht address followed by /?page=home, as set in Google.
  - name: OUTLOOK_CLIENT_ID
    group: Sign in with Microsoft
    default: ""
    description: >-
      A Microsoft OAuth client ID, for Outlook accounts.
  - name: OUTLOOK_CLIENT_SECRET
    group: Sign in with Microsoft
    default: ""
    description: >-
      Its client secret.
  - name: LOG_LEVEL
    group: General
    default: "WARNING"
    description: >-
      How much goes in the log: DEBUG, INFO, WARNING or ERROR.
---

# Cypht

Cypht is webmail for all your email accounts at once. Add any number of IMAP, JMAP and SMTP accounts (Gmail, Outlook, your own mail server) and RSS feeds, and read them in combined views like Everything, Unread and Flagged, or one account at a time. It needs nothing else: accounts and settings are kept in SQLite in the data folder.

## Features

- Many IMAP, JMAP and SMTP accounts in one place
- Combined Unread, Flagged, Sent and Everything views
- RSS and Atom feeds next to your mail
- Compose with an HTML editor, attachments and saved contacts
- Search across accounts, Sieve filters, two-step sign-in
- Many themes and languages, and a mobile layout

## How to use

1. Open `http://[ZIMAOS-IP-ADDRESS]:7180` and sign in as `admin` with the password from the app log (CREDENTIALS).
2. Open **Settings > Servers** and add your IMAP and SMTP accounts.
3. Read everything in **Everything** or **Unread**, or one account in its folder list.

## Before you install

The first account's password is in the **CREDENTIALS** box in the app logs and in `.admin_password` in `/DATA/AppData/cypht/data` (open it with the Files app). That account is an admin and can add more accounts. Gmail and Outlook need an app password (or the Google and Microsoft sign-in settings in the Variables tab). A mail server on your own network also needs `ALLOW_INTERNAL_SERVERS=true`. More optional settings are in the Variables tab; add them in the app settings.
