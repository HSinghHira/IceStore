---
source: https://github.com/Lawndlwd/quizz
screenshots: [Big screen lobby, Results and standings, Quiz editor, Player phones]
keywords: [quiz, live quiz, trivia, classroom, game night, buzzer, Kahoot, Quizizz]
services:
  - { name: Host (admin), path: /admin, icon: globe }
  - { name: Players, path: /play, icon: globe }
variables:
  - name: ADMIN_PASSWORD
    group: Accounts
    default: ""
    description: >-
      The super-admin password. Made on the first start and shown in the CREDENTIALS box (kept in icestore/secrets.env). Set your own here to replace it.
  - name: JWT_SECRET
    group: Accounts
    default: ""
    description: >-
      Signs sign-in tokens. Made on the first start (kept in icestore/secrets.env). At least 32 characters; changing it signs everyone out.
  - name: ALLOWED_DOMAIN
    group: Accounts
    default: ""
    description: >-
      Lets people with an email ending in this domain (like mycompany.com) make their own host account. Empty turns self sign-up off.
  - name: PUBLIC_URL
    group: Join links
    default: ""
    description: >-
      The address phones use in join links and QR codes, like http://[ZIMAOS-IP-ADDRESS]:7597 or https://quiz.example.com. Empty uses the host browser's address. Also editable in Settings.
  - name: UNSPLASH_ACCESS_KEY
    group: Media search
    default: ""
    description: >-
      Adds Unsplash photo search to the quiz editor. Openverse works without a key.
  - name: GIPHY_API_KEY
    group: Media search
    default: ""
    description: >-
      Adds GIPHY GIF search to the quiz editor.
---

# Quizz

Quizz is a small, free and open source live quiz game, like Kahoot. Put the quiz on a projector or TV and everyone plays from their phone: no app, no account, just a QR code. It has nine question types, including map pins, sorting and matching pairs, and a bank of 5,596 ready-made questions. One container and a SQLite file.

## Features

- Big-screen presentation mode, phones as controllers
- Nine question types with partial credit
- Question bank of 5,596 questions, including map questions
- Speed and streak bonuses, Pass and 50/50 jokers
- Accounts for other hosts, game history and custom branding
- Translations so players can follow in their own language

## How to use

1. Open the app log. The CREDENTIALS box shows the admin username and password.
2. Sign in at `/admin` and make a quiz, or pick questions from the bank.
3. Press Start. Players open `http://[ZIMAOS-IP-ADDRESS]:7597/play` or scan the QR code.

## Before you install

The admin password and the app's secret key are made on the first start. The password is shown in the CREDENTIALS box in the app log.

Upstream's published image is from March 2026 and does not start, so IceStore builds Quizz from upstream's source at one pinned commit.
