---
site: https://plainpad.org
source: https://github.com/alextselegidis/plainpad
screenshots: [Notes]
keywords: [notes, note taking, text, memo, Simplenote, Google Keep, Standard Notes]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: BASE_URL
    group: General
    default: "http://localhost:7964"
    description: >-
      The address of Plainpad, used in links it makes (password recovery
      emails).
  - name: DEBUG_MODE
    group: General
    default: "false"
    description: >-
      true shows error details.
---

# Plainpad

Plainpad is a plain note taking app for your home server. Notes are plain text in a clean monospace editor that saves as you type, with pinning, a quick filter and downloads. It works on phones and computers, can be installed as an app, and several people can each have their own account. MariaDB is built in, so it runs as one container.

## Features

- Plain text notes that save as you type
- Pin, filter and download notes
- Installable web app for phone and desktop
- Several users, each with their own notes
- Light and dark themes
- REST API
- MariaDB built in

## How to use

1. Open Plainpad and sign in as admin@example.org with the password from the app log.
2. Change the email and password on your profile page.
3. Click New note and start writing.

## Before you install

Sign in as `admin@example.org` with the **password from the CREDENTIALS box in the app log**. It replaces upstream's shared default (`12345678`) on the first start; set `ADMIN_PASSWORD` before the first start to pick your own. Change the email on your profile page. MariaDB runs inside the container.
