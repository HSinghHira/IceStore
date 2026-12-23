---
site: https://github.com/Ralex91/Razzia
source: https://github.com/Ralex91/Razzia
screenshots: [Join a game, Waiting for players, Question]
keywords: [quiz, game, party, trivia, classroom, Kahoot, events]
services:
  - { name: Play, path: /, icon: globe }
  - { name: Manager, path: /manager, icon: grid }
variables:
  - name: JWT_SECRET
    group: Security
    default: ""
    description: >-
      Signs manager sessions. Leave it empty: one is made on first start
      and kept in the config folder as .jwt_secret, so managers stay signed
      in after a restart. Set your own only with 32 or more random
      characters.
---

# Razzia

Razzia is a quiz game you host yourself. You show the questions on a big screen, players join from their phones with a game PIN, and everyone races to answer.

## Features

- Players join from any phone browser with a PIN
- Multiple-choice questions with a timer and points
- Make and edit quizzes on the manager page
- Results are saved after each game
- An example quiz to try right away

## How to use

1. Open Razzia from your dashboard and go to /manager.
2. Sign in with the manager password from the app log and start a quiz.
3. Players open the Razzia address on their phones and type the PIN.

## Before you install

You can type your own manager password in `MANAGER_PASSWORD`, or leave it empty: Razzia then makes one on first start and shows it in the app log, in the CREDENTIALS box. It is also saved as `.manager_password` in the config folder (`/DATA/AppData/razzia/config`). Your quizzes are in the config folder, which starts with an example quiz.
