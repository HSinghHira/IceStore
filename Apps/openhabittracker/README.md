---
source: https://github.com/Jinjinov/OpenHabitTracker
keywords: [habit tracker, habits, tasks, notes, household]
screenshots: [Habits, Habit details, Tasks, Notes]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ADMIN_PASSWORD
    group: Advanced
    default: "(made for you)"
    description: >-
      Administrator password. Blank means one is made and
      kept.
  - name: JWT_SECRET
    group: Advanced
    default: "(made for you)"
    description: >-
      Key that signs sign-ins for the apps. Blank means one is
      made and kept.
---

# OpenHabitTracker

OpenHabitTracker keeps your habits, tasks and notes in one place. Track how often you do each habit with a week grid and timers, plan tasks with due dates and checklists, and write notes in Markdown. This server version is for one person or a household: the administrator adds an account for each person, and the desktop and phone apps can sync with it.

## Features

- Habits with repeat goals, timers and a week grid
- Tasks with due dates, priorities and checklists
- Markdown notes
- Categories, priorities and search
- Accounts for each person in your home
- Sync with the desktop and phone apps

## How to use

1. Open the app and sign in with the admin user and password from the app log.
2. Add your habits, tasks and notes.
3. To add people in your home, click the person icon, then Accounts.

## Before you install


