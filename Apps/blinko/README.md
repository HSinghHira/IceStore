---
site: https://blinko.space/
source: https://github.com/blinkospace/blinko
keywords: [notes, note taking, quick notes, ai notes, memos, flomo, Memos]
screenshots: [Notes, Desktop and phone]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: DISABLE_SECURE_COOKIE
    group: Sign-in
    default: "true"
    description: >-
      Set false when you only open Blinko over https.
  - name: NEXTAUTH_URL
    group: Sign-in
    default: "http://localhost:1111"
    description: >-
      The address you open Blinko at. Only needed for sign-in
      providers.
  - name: NEXT_PUBLIC_BASE_URL
    group: General
    default: "http://localhost:1111"
    description: >-
      The address used in share links, like
      http://192.168.1.20:7074.
  - name: TRUST_PROXY
    group: General
    default: "1"
    description: >-
      Trust the address your reverse proxy sends.
  - name: NEXTAUTH_SECRET
    group: Advanced
    default: ""
    description: >-
      Empty uses the one made on first start.
---

# Blinko

Blinko is a place to jot down quick ideas. Write short notes in Markdown, tag them, and turn the good ones into longer notes later. With an AI model (OpenAI, Ollama and others) you can ask questions about all your notes. PostgreSQL is built in, so it is one container with nothing else to set up.

## Features

- Fast capture of short notes and ideas in Markdown
- Tags, archive, daily review and a resurfacing feed
- Ask questions about your notes with OpenAI, Ollama and more
- Attachments, images and voice notes
- Apps for desktop and phone, and an API
- Several users, with sharing

## How to use

1. Open Blinko right away and make the first account. It becomes the admin.
2. Write a note and add
3. Under Settings, AI, add your OpenAI key or Ollama address to ask your notes questions.

## Before you install

The first account made becomes the admin, so make yours right after installing.

Blinko's secure-only cookies are turned off so you can sign in over http on your home network. If you put it behind https, set DISABLE_SECURE_COOKIE to false.

AI features need an AI provider set in Blinko's settings; the rest works without one.
