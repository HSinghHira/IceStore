---
site: https://www.dragonflydb.io/
source: https://github.com/dragonflydb/dragonfly
keywords: [redis, memcached, cache, key value, in-memory, database, valkey, keydb]
variables:
  - name: DFLY_requirepass
    group: Sign-in
    default: ""
    description: >-
      Your own password. Leave it out to use the one made on first start,
      shown in the CREDENTIALS box.
  - name: DFLY_maxmemory
    group: Server
    default: ""
    description: >-
      Most memory Dragonfly may use, like 512mb or 2gb. By default it uses
      what the container allows.
  - name: DFLY_proactor_threads
    group: Server
    default: ""
    description: >-
      How many CPU threads to use. By default, all of them.
  - name: DFLY_snapshot_cron
    group: Snapshots
    default: ""
    description: >-
      Also save a snapshot on a schedule, in cron format, like */30 * * *
      *.
  - name: DFLY_cache_mode
    group: Server
    default: "false"
    description: >-
      Set to true to evict old keys when memory is full, like a cache.
---

# Dragonfly

Dragonfly is a modern in-memory data store, a drop-in replacement for Redis and Memcached. Point your apps, scripts and caches at it with any Redis client; it uses all your CPU cores and less memory than Redis for the same data.

## Features

- Works with Redis clients and commands, and the Memcached protocol
- Uses every CPU core, with high throughput on one small server
- Uses less memory than Redis for the same data
- Snapshots to disk, saved when it stops and loaded when it starts
- Pub/Sub, Lua scripts, transactions and JSON and search modules
- Password protected out of the box

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. In your app or script, use the Redis address redis://:PASSWORD@[ZIMAOS-IP-ADDRESS]:7588 with that password.
3. Test it with redis-cli -h [ZIMAOS-IP-ADDRESS] -p 7588 -a PASSWORD PING.

## Before you install

Dragonfly has no web page: your apps connect to it with a Redis client at `[ZIMAOS-IP-ADDRESS]:7588`. Every install makes its own password on first start, shown in the app's logs in the box marked CREDENTIALS and saved in `/DATA/AppData/dragonfly/data/.icestore-password`; to choose your own, set `DFLY_requirepass` in the app settings. The app starts in a few seconds.
