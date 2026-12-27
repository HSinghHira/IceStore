---
site: https://joeferner.github.io/redis-commander/
source: https://github.com/joeferner/redis-commander
screenshots: [Server info]
keywords: [redis commander, redis, redis gui, database, key value, admin]
variables:
  - name: HTTP_USER
    group: Login
    default: ""
    description: >-
      A username for the web page. Set it with HTTP_PASSWORD.
  - name: HTTP_PASSWORD
    group: Login
    default: ""
    description: >-
      The password for HTTP_USER.
  - name: READ_ONLY
    group: Server
    default: "false"
    description: >-
      Set to true to stop changes.
---

# Redis Commander

Redis Commander is a web page for looking at and editing Redis databases. Browse keys in a tree, see and change strings, hashes, lists, sets and streams, and run Redis commands.

## Features

- Tree of all keys
- Edit strings, hashes, lists, sets and streams
- Command line in the browser
- Several Redis servers at once
- Import and export

## How to use

1. Set REDIS_HOSTS in the app settings, like local:192.168.1.20:6379.
2. Open http://[ZIMAOS-IP-ADDRESS]:8188.
3. Browse and edit your keys.

## Before you install

Set REDIS_HOSTS to your Redis server before you install, like local:192.168.1.20:6379. Set HTTP_USER and HTTP_PASSWORD to ask for a login.
