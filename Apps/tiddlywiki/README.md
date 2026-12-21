---
source: https://github.com/TiddlyWiki/TiddlyWiki5
keywords: [wiki, notes, notebook, knowledge base, personal wiki]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: TW_USERNAME
    group: Sign-in
    default: "admin"
    description: >-
      User name the browser asks for, and the name that signs
      edits.
  - name: TW_PASSWORD
    group: Sign-in
    default: "(made for you)"
    description: >-
      Password. Blank means one is made and printed in the
      log.
  - name: TW_WIKINAME
    group: Wiki
    default: "mywiki"
    description: >-
      Folder name of the wiki inside the data folder.
  - name: NODE_MEM
    group: Advanced
    default: ""
    description: >-
      Memory limit for Node.js, in MB.
---

# TiddlyWiki

TiddlyWiki is a unique non-linear notebook for capturing, organising and sharing complex information. Write small notes called tiddlers, link and tag them, and build your own to-do lists, journals, knowledge bases and more. This is the Node.js server version: the wiki lives on ZimaOS, saves every change on its own, and opens from any browser.

## Features

- Small linked notes (tiddlers) with tags
- WikiText and Markdown
- Saves every change on the server
- Hundreds of plugins and themes
- Every tiddler is a plain file
- Browser sign-in with a password

## How to use

1. Open the app; the browser asks for the user and password from the app log.
2. Add a tiddler with the + button.
3. Link tiddlers with [[double brackets]].

## Before you install


