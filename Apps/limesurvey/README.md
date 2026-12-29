---
site: https://www.limesurvey.org
source: https://github.com/LimeSurvey/LimeSurvey
screenshots: [Survey editor, Array question, Map question]
keywords: [survey, forms, questionnaire, polls, research, feedback, Google Forms]
services:
  - { name: Web page, path: /admin, icon: globe }
variables:
  - name: ADMIN_EMAIL
    group: First start
    default: ""
    description: >-
      Email of the first admin.
  - name: PUBLIC_URL
    group: Network
    default: ""
    description: >-
      Public address of LimeSurvey, when it is behind a reverse proxy.
---

# LimeSurvey

LimeSurvey is an online survey tool. Build surveys with more than 30 question types, branching logic and quotas, share them by link or email invitation, and look at the answers in charts or export them. MariaDB runs inside the app.

## Features

- Over 30 question types with logic, branching and quotas
- Invitations, reminders and anonymous surveys
- Many languages per survey
- Statistics, charts and export to CSV, Excel and SPSS
- Themes and a survey template editor

## How to use

1. Open LimeSurvey from the your dashboard.
2. Sign in as admin with the password from the app's log.
3. Create a survey, add question groups and questions, then activate it.

## Before you install

The first admin password is made on the first start and shown in the CREDENTIALS box in the app's log. The database, uploads and the encryption keys are kept in the app's data folder; back the folder up, as encrypted answers cannot be read without the keys.
