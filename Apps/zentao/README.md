---
site: https://www.zentao.pm/
source: https://github.com/easysoft/zentaopms
screenshots: [Big screen, Statistics]
keywords: [project management, scrum, agile, kanban, bug tracker, test management, Jira, Redmine]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: PHP_MEMORY_LIMIT
    group: PHP
    default: "256M"
    description: >-
      Memory a single PHP request may use.
  - name: PHP_UPLOAD_MAX_FILESIZE
    group: PHP
    default: "128M"
    description: >-
      Largest file you can upload.
  - name: PHP_POST_MAX_SIZE
    group: PHP
    default: "128M"
    description: >-
      Largest form post; keep it at least as big as the upload limit.
  - name: PHP_MAX_EXECUTION_TIME
    group: PHP
    default: "120"
    description: >-
      Seconds a PHP request may run.
---

# ZenTao

ZenTao is project management built around Scrum and classic plans: product owners keep stories and roadmaps, teams run sprints and tasks with burndown charts, and testers write cases, run them and log bugs, all linked together. Kanban boards, documents, reports and a built-in help desk round it out. The image ships Apache, PHP and its own MariaDB in one container; IceStore gives every install its own database password.

## Features

- Products, stories, roadmaps and releases
- Scrum sprints, Waterfall plans and Kanban boards
- Tasks, time tracking and burndown charts
- Test cases, test runs and bug tracking
- Documents, reports and dashboards
- Feedback and ticket handling

## How to use

1. Open ZenTao and choose English at the top of the welcome page if you want it, then click Start installation.
2. Accept the license and pass the system check. On the config page the database settings are already filled in; keep them and click Next.
3. Wait for the tables, then pick a mode and create your admin account and company name.

## Before you install

ZenTao opens with its own install wizard on first start. Pick English at the top of the first page if you want it. The database settings on the wizard's config page are already filled in with this install's password, so keep them. You create the admin account at the end of the wizard. MariaDB runs inside the app. Email, LDAP and other settings are set inside ZenTao under Admin.
