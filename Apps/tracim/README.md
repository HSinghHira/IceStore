---
site: https://www.tracim-teamwork.com/
source: https://github.com/tracim/tracim
keywords: [collaboration, team workspace, document management, file sharing, kanban, wiki, webdav, caldav, Nextcloud, Confluence]
services:
  - { name: Web, path: /, icon: globe }
variables:
  - name: START_WEBDAV
    group: Features
    default: "1"
    description: >-
      1 turns on WebDAV at /webdav so you can open your spaces as a drive. 0
      turns it off.
  - name: START_CALDAV
    group: Features
    default: "1"
    description: >-
      1 turns on the agendas (CalDAV at /agenda). 0 turns them off.
  - name: TRACIM_USER__SELF_REGISTRATION__ENABLED
    group: Sign-up and accounts
    default: "False"
    description: >-
      True lets anyone who can reach Tracim make an account.
  - name: TRACIM_DEFAULT_LANG
    group: Server
    default: "en"
    description: >-
      The language for new users, like fr, de or pt.
  - name: TRACIM_EMAIL__NOTIFICATION__ACTIVATED
    group: Email (SMTP)
    default: "False"
    description: >-
      True sends email notifications. Also set the SMTP settings below.
  - name: TRACIM_EMAIL__NOTIFICATION__SMTP__SERVER
    group: Email (SMTP)
    default: ""
    description: >-
      Your email server, like smtp.gmail.com.
  - name: TRACIM_EMAIL__NOTIFICATION__SMTP__PORT
    group: Email (SMTP)
    default: "587"
    description: >-
      Your email server port.
  - name: TRACIM_EMAIL__NOTIFICATION__SMTP__USER
    group: Email (SMTP)
    default: ""
    description: >-
      The user name for your email server.
  - name: TRACIM_EMAIL__NOTIFICATION__SMTP__PASSWORD
    group: Email (SMTP)
    default: ""
    description: >-
      The password for your email server.
  - name: TRACIM_EMAIL__NOTIFICATION__FROM__EMAIL
    group: Email (SMTP)
    default: ""
    description: >-
      Who emails come from, like tracim@example.com.
---

# Tracim

Tracim is a collaboration platform for teams. Work is organised in shared spaces, and each space holds files with versions, notes, discussion threads, tasks, kanban boards, logbooks and an agenda. Members get notified of what changed, can comment on everything, and can mount a space as a network drive through WebDAV.

## Features

- Shared spaces with roles for readers, contributors, content managers and space managers
- Files with version history and previews of office documents, PDFs and images
- Rich-text notes, discussion threads, todos, kanban boards and logbooks
- Agendas per user and per space through CalDAV
- Public share links and upload links for people outside the team
- WebDAV access so you can open a space as a drive
- Interface in English, French, German, Portuguese and Arabic

## How to use

1. Before you install, set TRACIM_WEBSITE__BASE_URL to your ZimaOS address.
2. Open Tracim and sign in as admin@admin.admin with the password admin@admin.admin.
3. Change the admin email and password in your profile, then create a space and invite your team.

## Before you install

**Set `TRACIM_WEBSITE__BASE_URL` to `http://[ZIMAOS-IP-ADDRESS]:7569` with your ZimaOS IP before you install.** Tracim only loads its scripts from that address, so with the placeholder the page stays blank. The first admin is `admin@admin.admin` with password `admin@admin.admin`: change both as soon as you sign in. The image is amd64 only.
