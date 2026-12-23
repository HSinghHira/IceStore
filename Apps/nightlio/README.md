---
site: https://github.com/shirsakm/nightlio
source: https://github.com/shirsakm/nightlio
keywords: [mood tracker, journal, diary, mental health, habit, self care, Daylio]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ENABLE_GOOGLE_OAUTH
    group: Sign-in
    default: "0"
    description: >-
      Set to 1 to sign in with Google instead of the single local user.
      Set the three GOOGLE_ values too.
  - name: GOOGLE_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Your Google OAuth client ID.
  - name: GOOGLE_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Your Google OAuth client secret.
  - name: GOOGLE_CALLBACK_URL
    group: Sign-in
    default: ""
    description: >-
      The address Google sends you back to, like
      http://[ZIMAOS-IP-ADDRESS]:7914.
  - name: SECRET_KEY
    group: Secrets
    default: ""
    description: >-
      Signs sessions. Made on the first start; don't change it
      afterwards.
---

# Nightlio

Nightlio is a mood tracker and daily journal that you host yourself. Log how you feel on a five-point scale, tag what influenced it, write notes in Markdown, and see patterns on a calendar and in charts. The API and the web app run together in one container.

## Features

- Five-point mood scale with your own tags, like Sleep or Work
- Journal notes in Markdown for every entry
- Calendar, averages, streaks and statistics
- Goals and achievements to build the habit
- Works on phones and computers in the browser

## How to use

1. Open Nightlio. You are signed in to your own journal straight away.
2. Click Add Entry, pick a mood and tags, and write a note.
3. Check Statistics and History to see your patterns.

## Before you install

Nightlio runs in its self-host mode: there is one journal and no sign-in, so keep port 7914 on your home network. Its secrets are made on the first start and kept in `icestore-secrets.env` in the data folder. Google sign-in can be turned on in the Variables tab.
