---
site: https://redis.io/insight/
source: https://github.com/redis/RedisInsight
screenshots: [Analysis, Browser, Slow log, Workbench]
keywords: [redis insight, redis, database, gui, valkey, key value, admin]
variables:
  - name: RI_ENCRYPTION_KEY
    group: Security
    default: ""
    description: >-
      A key that encrypts saved database passwords. Leave it out
      to keep them unencrypted in the data folder.
  - name: RI_LOG_LEVEL
    group: Server
    default: "info"
    description: >-
      How much it logs: error, warn, info or debug.
---

# Redis Insight

Redis Insight is Redis' own visual tool for Redis and Valkey. You browse and edit keys, run commands in a built-in console with hints, watch memory and slow commands, and work with JSON, streams and search indexes.

## Features

- Browse filter and edit keys
- Workbench console with command hints
- Memory analysis and slow log
- JSON streams and search support
- Several databases in one list

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:7898.
2. Click Add Redis database and type its address, like 192.168.1.20 and port 6379.
3. Browse keys or open the Workbench to run commands.

## Before you install

Start the installation. It is ready in about ten seconds. Type database addresses with your ZimaOS IP, not localhost. The page has no login, so keep it on your home network.
