---
site: https://github.com/Veggies/openhabits
source: https://github.com/Veggies/openhabits
screenshots: [Today, Server settings]
keywords: [habit tracker, habits, Atomic Habits, Loop, Streaks, self improvement, goals]
variables:
  - name: PUBLIC_URL
    group: Address
    default: ""
    description: >-
      Your own domain when a reverse proxy is in front of it.
  - name: TRUST_PROXY
    group: Address
    default: "false"
    description: >-
      Set true when the app is behind a reverse proxy.
---

# OpenHabits

OpenHabits is a habit tracker built around the ideas of Atomic Habits. Build habits or break them, start small and grow them, and keep every device in sync with your own server. Each person in your home gets a private account, and there are apps for iPhone, iPad, Mac, Windows and Linux as well as the web.

## Features

- Build good habits or break bad ones
- Start small and grow a habit over time
- Weekly review and check-ins
- A private account for each person
- Sync with apps for iPhone, iPad, Mac, Windows and Linux
- Add a device with a code, without typing a password

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8658 in your browser.
2. Make your account on the setup page. The first account owns the server.
3. Add your phone or computer with the code under Devices.

## Before you install

Make your account right after the install. Until then anyone on your network who opens the page could make it. To use the apps away from home, forward the secure port 8659 on your router to your ZimaOS, or use a reverse proxy. This is a beta in its 0.x releases, so expect a few rough edges. More settings are in the Variables tab; add them in the app settings.
