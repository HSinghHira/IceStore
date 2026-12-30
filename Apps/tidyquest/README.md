---
source: https://github.com/TidyQuest/TidyQuest
screenshots: [Today, Rooms, Leaderboard, Rewards]
keywords: [chores, family, household, tasks, gamification, rewards, kids, Grocy]
variables:
  - name: ADMIN_RESET_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      Forgot the parent password? Set a new one here, restart,
      then remove it and restart again.
  - name: JWT_SECRET
    group: Security
    default: ""
    description: >-
      The key that signs sign-ins. Made on first start when empty.
---

# TidyQuest

TidyQuest makes chores fun. Parents add rooms and tasks, children earn points, badges and streaks for doing them, and everyone sees a family leaderboard. Points can be swapped for rewards the parents set. It works in the browser and as an app on phones and tablets.

## Features

- Chores by room with points
- Streaks, badges and a family leaderboard
- Rewards the children can spend points on
- Repeating tasks and reminders
- Parent and child accounts
- Works as an app on phones

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8704.
2. Register the first account. It becomes the parent (admin).
3. Follow the setup steps to add your family, rooms and chores.

## Before you install

The first account you register is the parent account. Make it straight after you install. More settings are in the Variables tab; add them in the app settings.
