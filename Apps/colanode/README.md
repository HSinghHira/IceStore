---
site: https://colanode.com
source: https://github.com/colanode/colanode
screenshots: [Database with views, Chat, Page editor, Files]
keywords: [workspace, team chat, notes, wiki, databases, Slack, Notion, local-first]
variables:
  - name: COLANODE_NAME
    group: Server
    default: "Colanode"
    description: >-
      The server name the apps show.
  - name: MAX_FILE_SIZE
    group: Files
    default: "524288000"
    description: >-
      Largest file people can upload, in bytes (500 MB by default).
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Mail server for sign-up codes and invitations. Blank turns email off.
  - name: SMTP_PORT
    group: Email
    default: "587"
    description: >-
      Mail server port.
  - name: SMTP_SECURE
    group: Email
    default: "false"
    description: >-
      true for a mail server that uses TLS from the start (port 465).
  - name: SMTP_USER
    group: Email
    default: ""
    description: >-
      Mail server user name.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: SMTP_FROM
    group: Email
    default: "colanode@example.com"
    description: >-
      The address Colanode's emails come from.
---

# Colanode

Colanode is an open alternative to Slack and Notion that keeps working offline. In one workspace your team chats in channels and direct messages, writes pages with a rich editor, builds databases with views, and shares files. The apps keep a full copy on your device and sync with this server when they are online, with real-time edits merged without conflicts.

## Features

- Channels and direct messages
- Pages with a rich, collaborative editor
- Databases with table, board and calendar views
- File sharing and folders
- Works offline and syncs when back online
- Desktop apps for Windows, macOS and Linux

## How to use

1. Install the Colanode desktop app from colanode.com on your computer.
2. In the app, add a server with the address http://[ZIMAOS-IP-ADDRESS]:8503.
3. Create your account on that server and invite your team to your workspace.

## Before you install

Use the Colanode desktop app and add the server address http://[ZIMAOS-IP-ADDRESS]:8503 in it. The web app on port 8504 works only over https, because browsers block what it needs on plain http. Put a reverse proxy with your domain in front of it to use it. New accounts are approved automatically, so anyone who can reach the server can sign up. Set COLANODE_VERIFICATION to manual to approve them yourself.
