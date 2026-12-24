---
source: https://github.com/aranticlabs/bugpin
screenshots: [Dashboard, Dark mode, Widget]
keywords: [bug reporting, bug tracker, feedback widget, screenshots, screen recording, QA, Marker.io, BugHerd, Usersnap]
services:
  - { name: Admin Console, path: /, icon: globe }
variables:
  - name: ADMIN_PASSWORD
    group: Sign-up and accounts
    default: "changeme123"
    description: >-
      The first admin password, read only on the first start. It works once;
      BugPin asks for a new one after the first sign-in.
  - name: LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      Set to debug for more detailed logs.
---

# BugPin

BugPin is a self-hosted visual bug reporting tool. Add one script tag to your web app and visitors can send a bug with a screenshot or a screen recording, drawn-on notes and browser details. You triage the reports in the Admin Console, like Marker.io, BugHerd or Usersnap.

## Features

- Widget with one script tag, for React, Vue, Angular, Svelte or plain pages
- Screenshots with pen, shapes, arrows, text and privacy blur
- Screen recordings, with optional microphone
- Failed network calls, console errors and device details added by itself
- Several projects, GitHub Issues forwarding, light and dark mode

## How to use

1. Open BugPin from your dashboard and sign in with your `ADMIN_EMAIL` and the first password `changeme123`.
2. Pick a new password when asked.
3. Make a project, copy its widget script tag and paste it into your web app.

## Before you install

Set `ADMIN_EMAIL` to your email. The first admin password is upstream's `changeme123` (or `ADMIN_PASSWORD` if you add it before the first start); it works only once, and BugPin makes you choose a new one at the first sign-in, so sign in right after installing. The Admin Console is on `http://[ZIMAOS-IP-ADDRESS]:7514`; the widget on your sites loads from the same address, so use an address your visitors can reach (a reverse proxy with your domain for public sites, then set `TRUST_PROXY=auto`). The image is amd64 only. More settings are in the Variables tab and are added in the app settings.
