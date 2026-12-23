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
      Signs manager sessions. Leave it empty for a new one each start
      (managers sign in again after a restart), or set 32 or more random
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

1. Open Razzia from the your dashboard and go to /manager.
2. Sign in with your manager password and start a quiz.
3. Players open the Razzia address on their phones and type the PIN.

## Before you install

Type your own manager password in `MANAGER_PASSWORD` before you install; the manager page stays locked while it is empty. Your quizzes are in the config folder, which starts with an example quiz.
