---
site: https://thelounge.chat
source: https://github.com/thelounge/thelounge
screenshots: [Chat]
keywords: [irc, irc client, chat, bouncer, znc, libera, web chat]
variables:
  - name: THELOUNGE_ADMIN_USER
    group: Sign-up and accounts
    default: "admin"
    description: >-
      The name of the first user, made on the first start only.
  - name: THELOUNGE_ADMIN_PASSWORD
    group: Sign-up and accounts
    default: ""
    description: >-
      The first user's password. Leave it out to get a random one, shown
      in the CREDENTIALS box in the log. Only used on the first start.
---

# The Lounge

The Lounge is an IRC client in your browser. It stays connected to your IRC networks all the time, so you can close the tab, open it again on your phone and read what you missed.

## Features

- Always connected, like a bouncer, with your history kept on the server
- Works in any browser on desktop and phone, and as an app you can install
- Push notifications, link previews and file uploads
- Several networks and channels per user, and several users
- Themes, plugins and a searchable message history

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS. The user is admin.
2. Open The Lounge from the your dashboard and sign in.
3. Pick an IRC network, like Libera.Chat, and join a channel.

## Before you install

The Lounge runs in private mode, so everyone needs a user to sign in. The first user, admin, is made on first start with its own password, shown in the app's logs in the box marked CREDENTIALS and saved in `/DATA/AppData/thelounge/data/.icestore-admin-password`. To add more users, open the app's terminal and run `thelounge add <name>`. Other settings, like the default network, are in `config.js` in the same folder; restart the app after you change it. The app starts in a few seconds.
