---
site: https://github.com/slurdge/goeland
source: https://github.com/slurdge/goeland
screenshots: [Email digest in light and dark mode, Imgur digest]
keywords: [rss, atom, feeds, email digest, newsletter, rss to email, news, rss2email, Blogtrottr]
services:
  - { name: Status page, path: /, icon: info }
variables:
  - name: GOELAND_MINIFLUX_API_TOKEN
    group: Sources
    default: ""
    description: >-
      API key from your Miniflux instance, needed only for sources with
      type = "miniflux". You can also put it in config.toml.
---

# Goeland

Goeland reads RSS, Atom and JSON feeds, filters them and sends them to you as tidy email digests, or writes them as HTML files. It runs in the background on the schedule you pick. Goeland has no settings page: you set it up in one `config.toml` file, and IceStore adds a small status page that lists the digests and shows the log.

## Features

- Clean HTML emails that read well on phones and in webmail
- Over 20 filters: only new entries, only today, full article text, digest, table of contents, language and more
- A schedule per pipe (every morning, every 6 hours, every Monday)
- Feeds, Imgur tags, Miniflux and merged sources
- Starts with a Hacker News digest written as an HTML file, so you see it work before setting up email

## How to use

1. Open Goeland from your dashboard. The status page lists the digests and shows the log.
2. In the Files app, open `AppData/goeland/data/config.toml`.
3. Add your feeds under `[sources]` and a pipe for each digest under `[pipes]`.
4. For email, fill in the `[email]` section and use `destination = "email"` in a pipe.
5. Restart the app so Goeland reads the new config.

## Before you install

Nothing needs to be set. On the first start IceStore writes a starter `config.toml` that saves a Hacker News digest as an HTML file every 6 hours, so the status page at `http://[ZIMAOS-IP-ADDRESS]:7468` shows a digest within a minute.

To get your own feeds by email, change the file like this and restart the app:

```toml
[email]
host = "smtp.gmail.com"
port = 587
username = "you@gmail.com"
password = "your app password"

[sources.myblog]
url = "https://example.com/feed.xml"
type = "feed"
filters = ["unseen", "digest", "includelink"]

[pipes.morning]
source = "myblog"
destination = "email"
email_from = "Goeland <you@gmail.com>"
email_to = ["you@gmail.com"]
cron = "0 7 * * *"
```

Every source type, filter and option is in the [Goeland guide](https://github.com/slurdge/goeland#usage). If Goeland stops because of a mistake in the file, the status page shows the error in the log and it tries again every 30 seconds.
