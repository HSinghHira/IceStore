---
site: https://github.com/fsinfuhh/Bitpoll
source: https://github.com/fsinfuhh/Bitpoll
screenshots: [Create a poll, Voting on dates, Poll results]
keywords: [poll, scheduling, meeting, doodle, survey, dates, vote]
services:
  - { name: Web page, path: /, icon: globe }
---

# Bitpoll

Bitpoll is a web app for scheduling meetings and running polls, like a self-hosted Doodle. Make a date poll, share the link, and see at a glance which time suits most people. It also does polls with free text or numbers. Data is kept in a SQLite database.

## Features

- Date and time polls to find a meeting slot
- Polls with free text, numbers or your own choices
- Answer with or without an account
- Groups and private polls
- Many languages

## How to use

1. Open Bitpoll from the your dashboard.
2. Register an account, or make a poll straight away.
3. Share the poll link with the people you want to ask.

## Before you install

Bitpoll writes its settings file, with its own secret keys, to the app's config folder on the first start, and keeps its SQLite database in the data folder. Edit the settings file to set up email or other options, then restart the app.
