---
site: https://docassemble.org
source: https://github.com/jhpyle/docassemble
screenshots: [Interview]
keywords: [document automation, forms, interviews, legal, pdf, word, questionnaire, HotDocs]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: DAHOSTNAME
    group: Server
    default: ""
    description: >-
      The domain people use, like docs.example.com. Needed for links in
      emails.
  - name: BEHINDHTTPSLOADBALANCER
    group: Server
    default: "false"
    description: >-
      Set to true when an https reverse proxy is in front of docassemble.
  - name: LOCALE
    group: Server
    default: "en_US.UTF-8 UTF-8"
    description: >-
      Language and character set of the server.
---

# docassemble

docassemble turns forms and documents into friendly online interviews. You write the questions and the logic, people answer them in a browser, and docassemble assembles the finished Word or PDF documents. This is docassemble's own all-in-one image, with its database and workers inside.

## Features

- Interviews with any logic, written in YAML and Python
- Makes Word, PDF and RTF documents from the answers
- Built-in playground for writing interviews in the browser
- E-signatures, file uploads and multiple languages
- User accounts, roles and an API

## How to use

1. Open docassemble from the your dashboard.
2. Sign in as admin@example.com with the password password, then set your own.
3. Open the Playground from the menu to write your first interview.

## Before you install

docassemble is large: the first start takes five to ten minutes and it needs about 4 GB of memory. The first sign-in is `admin@example.com` with the password `password`, and docassemble makes you change it right away. Its data, including its database, is saved to the backup folder of the app when it stops, so give it time to shut down.
