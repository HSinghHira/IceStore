---
site: https://github.com/DerKezorm/nextasks
source: https://github.com/DerKezorm/nextasks
screenshots: [Today, Task, Board]
keywords: [tasks, to-do, family, Todoist, Microsoft To Do, chores, lists]
variables:
  - name: NEXTASKS_SETUP_TOKEN
    group: Setup
    default: ""
    description: >-
      Your own setup code for the first account, at least 16
      characters. Empty means a code is written to the log.
  - name: NEXTASKS_PUBLIC_URL
    group: Address
    default: ""
    description: >-
      The address people use to reach nextasks, for links and
      sign-in providers. It can also be set in the app.
  - name: NEXTASKS_TRUSTED_PROXIES
    group: Address
    default: ""
    description: >-
      The address or network of your reverse proxy, so the real
      visitor address is used.
  - name: NEXTASKS_SECRET_KEY
    group: Security
    default: ""
    description: >-
      The key that protects sign-ins and stored passwords. Empty
      means it is made on first start in /data/secret.key.
  - name: NEXTASKS_COOKIE_SECURE
    group: Security
    default: "auto"
    description: >-
      Set on when you reach the app only through an https proxy.
---

# nextasks

nextasks keeps the tasks of a family or a small group on your own server. Spaces have members and lists, tasks have due dates and repeats and can go to several people. Reports come by mail and reminders as browser notifications.

## Features

- Spaces with members and lists
- Due dates, repeats and priorities
- Tasks for several people at once
- Board and list views
- Reports by mail
- Reminders in the browser

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8653 in your browser.
2. Open the nextasks log in the ZimaOS app settings and copy the setup code.
3. Type the setup code and make your account. The first account runs the server.

## Before you install

Nothing needs to be set before you install. The setup code for the first account is in the app log. Back up the data folder. It holds the database and the key nextasks made for itself on first start. More settings are in the Variables tab; add them in the app settings.
