---
source: https://github.com/tchapi/davis
keywords: [caldav, carddav, webdav, calendar, contacts, sync]
screenshots: [Dashboard, Edit user, Calendar sharing, Status page]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: CALDAV_ENABLED
    group: Features
    default: "true"
    description: >-
      Turn calendars on or off.
  - name: CARDDAV_ENABLED
    group: Features
    default: "true"
    description: >-
      Turn contacts on or off.
  - name: WEBDAV_ENABLED
    group: Features
    default: "false"
    description: >-
      Turn WebDAV files on.
  - name: PUBLIC_CALENDARS_ENABLED
    group: Features
    default: "true"
    description: >-
      Allow calendars to be made public.
  - name: BIRTHDAY_REMINDER_OFFSET
    group: Features
    default: "PT9H"
    description: >-
      When birthday reminders fire, as a time offset.
  - name: MAILER_DSN
    group: Email
    default: ""
    description: >-
      Mail server for invitations, like
      smtp://user:pass@smtp.example.com:587.
  - name: INVITE_FROM_ADDRESS
    group: Email
    default: "no-reply@example.org"
    description: >-
      From address for invitations.
  - name: AUTH_METHOD
    group: Sign-in
    default: "Basic"
    description: >-
      How apps sign in: Basic, Digest, IMAP or LDAP.
  - name: IMAP_AUTH_URL
    group: Sign-in
    default: ""
    description: >-
      IMAP server for sign-in, when AUTH_METHOD is IMAP.
  - name: LDAP_AUTH_URL
    group: Sign-in
    default: ""
    description: >-
      LDAP server for sign-in, when AUTH_METHOD is LDAP.
  - name: LDAP_DN_PATTERN
    group: Sign-in
    default: "mail=%u"
    description: >-
      LDAP user pattern.
  - name: SYMFONY_TRUSTED_PROXIES
    group: Web
    default: ""
    description: >-
      Your reverse proxy addresses, like
      127.0.0.1,REMOTE_ADDR, so https links are right.
  - name: DATABASE_DRIVER
    group: Database
    default: "sqlite"
    description: >-
      Database type: sqlite, mysql or postgresql.
  - name: DATABASE_URL
    group: Database
    default: "sqlite:////data/davis-database.db"
    description: >-
      Database connection.
  - name: APP_SECRET
    group: Advanced
    default: "(made for you)"
    description: >-
      Key for sign-in sessions. Blank means one is made and
      kept.
  - name: ADMIN_PASSWORD
    group: Advanced
    default: "(made for you)"
    description: >-
      Dashboard admin password. Blank means one is made and
      kept.
---

# Davis

Davis is a calendar and contacts server built on sabre/dav, with a simple dashboard to manage it. Make users, calendars and address books in the browser, share calendars between people, and connect phones and computers with any CalDAV or CardDAV app, like DAVx5, Thunderbird or the Apple Calendar and Contacts apps. It can also serve files over WebDAV.

## Features

- CalDAV calendars and CardDAV contacts
- Dashboard to manage users, calendars and address books
- Share calendars with other users
- Public calendars and birthday calendars
- Optional WebDAV files
- Sign in with IMAP or LDAP

## How to use

1. Open the app and sign in with the admin user and password from the app log.
2. Make a user, then a calendar and an address book for it.
3. In your calendar or contacts app, add a CalDAV or CardDAV account with http://[ZIMAOS-IP-ADDRESS]:7242/dav/ and that user.

## Before you install


