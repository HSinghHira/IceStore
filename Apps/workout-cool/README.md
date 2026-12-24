---
site: https://workout.cool
source: https://github.com/Snouzy/workout-cool
keywords: [fitness, workout, exercise, training, gym, progress tracking, Hevy, Strong, wger]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Mail server for password reset emails.
  - name: SMTP_PORT
    group: Email
    default: ""
    description: >-
      Port of the mail server.
  - name: SMTP_USER
    group: Email
    default: ""
    description: >-
      User name for the mail server.
  - name: SMTP_PASS
    group: Email
    default: ""
    description: >-
      Password for the mail server.
  - name: SMTP_FROM
    group: Email
    default: ""
    description: >-
      Sender, like Workout Cool <noreply@example.com>.
  - name: SMTP_SECURE
    group: Email
    default: "false"
    description: >-
      Set true for SSL.
  - name: GOOGLE_CLIENT_ID
    group: Google sign-in
    default: ""
    description: >-
      Google OAuth client id.
  - name: GOOGLE_CLIENT_SECRET
    group: Google sign-in
    default: ""
    description: >-
      Google OAuth client secret.
  - name: BETTER_AUTH_SECRET
    group: Secrets
    default: ""
    description: >-
      Made on the first start.
---

# Workout.cool

Workout.cool is a fitness coaching app. Build workouts by muscle group and equipment from a large library of exercises with videos, follow ready programs, and track your sessions and progress over time. PostgreSQL runs inside the app.

## Features

- Exercise library with videos and muscle groups
- Workout builder by equipment and target muscles
- Ready training programs
- Session tracking and statistics
- Many languages

## How to use

1. Open Workout.cool from the your dashboard.
2. Sign up for an account.
3. Build a workout from the exercise library and start a session.

## Before you install

`BETTER_AUTH_URL` must be the address you open Workout.cool at, like `http://192.168.1.20:7740`, for sign-in to work. The exercise library is imported on the first start. Password reset emails need the `SMTP_*` settings.
