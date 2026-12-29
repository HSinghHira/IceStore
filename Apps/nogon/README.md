---
site: https://nogon.eu
source: https://github.com/asciimoo/nogon
screenshots: [Search results with a page preview]
keywords: [search engine, browsing history, full text search, bookmarks, web archive, MCP, Hister]
variables:
  - name: NOGON__APP__ACCESS_TOKEN
    group: Access
    default: ""
    description: >-
      A secret word people must type to use Nogon. Leave it empty
      for no sign-in. Use a long random word.
  - name: NOGON__APP__USER_HANDLING
    group: Access
    default: "false"
    description: >-
      Set to true for separate user accounts. Make the first admin
      with nogon user create --offline --admin while Nogon is
      stopped.
---

# Nogon

Nogon (formerly Hister) saves the full text of every web page you visit and of the files you choose, so you can find something again by a phrase you remember. Search from the web page, the terminal or an AI assistant over MCP. Nothing leaves your server.

## Features

- Full text search of the pages you visit, not only titles and links
- Browser extensions for Firefox and Chrome save pages as you browse
- Imports your browser history, bookmarks and local files
- A query language with phrases, fields and filters
- MCP server so AI assistants can search your history
- Rules to skip or prioritise sites, and optional user accounts

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8575 in your browser.
2. Install the Nogon extension for Firefox or Chrome.
3. In the extension settings, set the server address to http://[ZIMAOS-IP-ADDRESS]:8575 and the access token if you set one.
4. Browse the web, then search for a phrase from a page you saw.

## Before you install

In the app settings, change NOGON__SERVER__BASE_URL so it has your ZimaOS address in place of [ZIMAOS-IP-ADDRESS]. Anyone on your network can open Nogon until you set an access token. Add NOGON__APP__ACCESS_TOKEN in the app settings with a long random word, then sign in with it. More settings are in the Variables tab; add them in the app settings.
