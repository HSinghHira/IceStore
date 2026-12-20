---
screenshots: [Repository, Dashboard, Admin panel]
site: https://gogs.io/
keywords: [git, code hosting, repositories, git server, GitHub]
services:
  - { name: Gogs, path: /, icon: globe }
---

# Gogs

Gogs is a small, simple Git service you run yourself. It keeps your repositories at home with a familiar web page, issues, pull requests and a wiki, and it runs happily on small machines.

## Features

- Git over HTTP and SSH
- Issues, pull requests, milestones and labels
- Wikis and webhooks (Slack, Discord, Dingtalk and more)
- Organizations and teams
- Mirror repositories from GitHub and other sites
- Very light on memory and CPU

## How to use

1. Open Gogs from your dashboard. You see the install page first.
2. Keep SQLite3. Set Domain to your ZimaOS IP and Application URL to `http://[ZIMAOS-IP-ADDRESS]:7024/` so clone links work.
3. Open Admin Account Settings at the bottom, make the admin and click Install Gogs.
4. Click + and New Repository, then push your code.

## Before you install

Right after installing, open `http://[ZIMAOS-IP-ADDRESS]:7024` and fill in the install page; until you do, anyone on your network can. Keep SQLite3, set Domain to your ZimaOS IP and Application URL to `http://[ZIMAOS-IP-ADDRESS]:7024/`, and make the admin account at the bottom. Git over SSH is on port 7025 (`ssh://git@[ZIMAOS-IP-ADDRESS]:7025/user/repo.git`). It is ready in under a minute.

## Settings

Gogs reads its settings from one file, not from app variables. On the first start IceStore writes it with this install's own secret key, SQLite and the built-in SSH server; the install page then adds your answers. To change sign-up, email (SMTP), sign-in rules and anything else in Gogs' [configuration cheat sheet](https://github.com/gogs/gogs/blob/main/conf/app.ini), open the Files app, edit `AppData/gogs/data/gogs/conf/app.ini`, and restart Gogs. For example:

```ini
[auth]
DISABLE_REGISTRATION = true

[email]
ENABLED = true
HOST    = smtp.example.com:587
FROM    = Gogs <git@example.com>
USER    = git@example.com
PASSWORD = your-password
```

Keep `SECRET_KEY`, `RUN_USER = git`, `SSH_LISTEN_PORT = 2222` and the `/data/...` paths as they are.
