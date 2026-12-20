---
site: https://www.rocket.chat/
source: https://github.com/RocketChat/Rocket.Chat
keywords: [chat, team chat, messaging, video calls, Slack, Microsoft Teams]
screenshots: [Channel with thread and call, Desktop and mobile]
services:
  - { name: Rocket.Chat, path: /, icon: globe }
  - { name: API info, path: /api/info, icon: code }
variables:
  - name: ADMIN_USERNAME
    group: First admin
    default: "admin"
    description: >-
      The first admin's user name. Only used on the very first start, while
      there is no admin yet.
  - name: ADMIN_EMAIL
    group: First admin
    default: ""
    description: >-
      The first admin's email address, like you@example.com. Only used on
      the very first start.
  - name: ADMIN_NAME
    group: First admin
    default: "Administrator"
    description: >-
      The first admin's display name. Only used on the very first start.
  - name: OVERWRITE_SETTING_Accounts_RegistrationForm
    group: Sign-up
    default: ""
    description: >-
      Public lets anyone with the address sign up; Disabled leaves only
      invited users. Blank keeps the choice made in Administration.
  - name: OVERWRITE_SETTING_SMTP_Host
    group: Email (SMTP)
    default: ""
    description: >-
      Your mail server, like smtp.gmail.com. Email can also be set in
      Administration > Settings > Email > SMTP.
  - name: OVERWRITE_SETTING_SMTP_Port
    group: Email (SMTP)
    default: ""
    description: >-
      Your mail server's port, like 465 or 587.
  - name: OVERWRITE_SETTING_SMTP_Username
    group: Email (SMTP)
    default: ""
    description: >-
      The user name for your mail server.
  - name: OVERWRITE_SETTING_SMTP_Password
    group: Email (SMTP)
    default: ""
    description: >-
      The password for your mail server.
  - name: OVERWRITE_SETTING_From_Email
    group: Email (SMTP)
    default: ""
    description: >-
      The sender address, like chat@example.com.
  - name: OVERWRITE_SETTING_FileUpload_Storage_Type
    group: Files
    default: ""
    description: >-
      Where uploaded files go. Blank or GridFS keeps them in the database;
      FileSystem keeps them in the data folder (set the path to
      /app/uploads in Administration > Settings > File Upload).
  - name: OVERWRITE_SETTING_FileUpload_MaxFileSize
    group: Files
    default: ""
    description: >-
      The largest upload in bytes, like 104857600 for 100 MB. -1 means no
      limit. The gateway stops uploads over 200 MB.
  - name: MONGO_CACHE_GB
    group: Database
    default: "0.5"
    description: >-
      How much memory (in GB) MongoDB may use as its cache. Raise it, with
      the app's memory limit, for many users.
---

# Rocket.Chat

Rocket.Chat is an open-source team chat, like Slack, that runs on your own server. Talk in channels, direct messages and threads, share files, and use the desktop and mobile apps. This app has Rocket.Chat and its MongoDB database in one container.

## Features

- Channels, private groups, direct messages and threads
- File sharing, emoji reactions, mentions and search
- Desktop apps and iPhone and Android apps
- Video calls through a conference app of your choice
- Integrations, webhooks, bots and a marketplace of apps
- Roles, permissions, two-factor sign-in and LDAP or OAuth sign-in

## How to use

1. In the app settings, change `PUBLIC_URL` to your ZimaOS IP, like `http://192.168.1.20:7028`.
2. Wait for the first start (2 to 4 minutes), then open the app's logs and copy the admin password from the CREDENTIALS box.
3. Open Rocket.Chat, sign in as admin and fill in the short setup wizard.
4. Invite people from Administration > Users, or turn on sign-up.

## Before you install

Set `PUBLIC_URL` to `http://[ZIMAOS-IP-ADDRESS]:7028` with your ZimaOS IP first: Rocket.Chat puts it in links, emails and the mobile apps, and until it is set other addresses only show a note. The first start takes 2 to 4 minutes while MongoDB sets itself up. The first admin (`admin` and a password made for this install) is in the CREDENTIALS box in the app's logs and in `AppData/rocketchat/data/admin-login.txt` in the Files app; change the password after signing in. The setup wizard offers to register with Rocket.Chat Cloud; that is optional, but push notifications to the phone apps and the marketplace need it.

To use the phone apps away from home, point a reverse proxy or tunnel with your own domain and https at port 7028 and set `PUBLIC_URL=https://chat.example.com`. Any admin setting can be fixed from the app settings with `OVERWRITE_SETTING_<setting id>` (see the Variables tab). The app runs privileged because MongoDB and Rocket.Chat each run in their own upstream filesystem inside the container. Give it at least 2 GB of memory.
