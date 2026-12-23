---
site: https://github.com/nymanjens/quizmaster
source: https://github.com/nymanjens/quizmaster
screenshots: [Big screen and a team's phone]
keywords: [quiz, trivia, pub quiz, party, game, Kahoot, buzzer]
services:
  - { name: Quiz, path: /, icon: globe }
---

# Quizmaster

Quizmaster runs a quiz night in the browser. Show the quiz on a TV or projector, and let teams join on their phones to answer multiple-choice, text, ordering and multi-answer questions, with pictures, sound and video. You control the rounds and timers from the master view and score the answers as you go. The whole quiz is written in one YAML file.

## Features

- Big-screen quiz view and a phone page for each team
- Multiple choice, text, ordering and multi-answer questions
- Pictures, audio and video in questions and answers
- Timers, scores and bonus points for the first right answer
- Master controls behind a password
- The whole quiz in one YAML file; English, Dutch and German

## How to use

1. Open Quizmaster on the big screen. The first start loads a demo quiz.
2. Click the padlock and type the master password from the app log to get the controls.
3. Teams open the same address on their phones, pick a name and answer.
4. Write your own quiz in quiz-config.yml in the quiz folder and restart the app.

## Before you install

The first start copies upstream's **demo quiz** into `/DATA/AppData/quizmaster/quiz` and gives it a per-install **master password**, shown in the CREDENTIALS box of the app log. Edit `quiz-config.yml` there ([format](https://github.com/nymanjens/quizmaster/blob/master/conf/quiz/quiz-config.yml)) and restart the app to load your own quiz; the app won't start if the file has an error, and the log says where. Upstream's image is amd64 only.
