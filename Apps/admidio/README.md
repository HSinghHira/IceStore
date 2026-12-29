---
site: https://www.admidio.org/
source: https://github.com/Admidio/admidio
screenshots: [Overview, Members list, Photos]
keywords: [member management, club, association, membership, events, crm, organization, mailing list, ClubExpress, Wild Apricot]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ADMIDIO_MAIL_RELAYHOST
    group: Email
    default: ""
    description: >-
      A mail server that sends Admidio's emails, like smtp.example.com:25. Admidio's own SMTP settings in the web page also work.
  - name: ADMIDIO_ORGANISATION
    group: Server
    default: ""
    description: >-
      The short name of the organisation picked by default at sign-in, when you run several.
  - name: ADMIDIO_LOGIN_FOR_UPDATE
    group: Server
    default: "1"
    description: >-
      Set to 0 so database updates after a new version do not ask for an admin sign-in.
  - name: ADMIDIO_PASSWORD_HASH_ALGORITHM
    group: Server
    default: "DEFAULT"
    description: >-
      How passwords are stored: DEFAULT, ARGON2ID, ARGON2I, BCRYPT or SHA512.
---

# Admidio

Admidio is a member management system for clubs, associations and other organisations. Keep a member list with your own profile fields, give people roles and rights, plan events with sign-ups, share documents and photo albums, send group emails and make lists. Members sign in and keep their own details up to date. MariaDB comes with the app.

## Features

- Member profiles with your own fields, roles and groups
- Events with sign-ups, a calendar and iCal feeds
- Lists, CSV import and export, birthdays
- Group emails, announcements and a forum-like guestbook
- Documents, files and photo albums
- Several organisations in one install, two-factor sign-in

## How to use

1. Set `ADMIDIO_ROOT_PATH` to `http://[ZIMAOS-IP-ADDRESS]:7611` with your ZimaOS IP before you install.
2. Open Admidio from your dashboard and follow the installer: name your organisation and make the admin account.
3. Sign in and add your members.

## Before you install

**You must set `ADMIDIO_ROOT_PATH` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7611`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7611`, or your https domain. MariaDB runs inside the app; its database and password are made on the first start and kept in the app folder. On the first visit Admidio's installer asks for your organisation and the admin account. Email is sent through a relay you set in `ADMIDIO_MAIL_RELAYHOST`, or through the SMTP settings in Admidio. More settings are in the Variables tab; add them in the app settings.
