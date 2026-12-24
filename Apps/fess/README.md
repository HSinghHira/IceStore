---
site: https://fess.codelibs.org
source: https://github.com/codelibs/fess
screenshots: [Search results, Web crawler settings]
keywords: [search engine, enterprise search, crawler, opensearch, elasticsearch, full text search, file search, intranet search]
services:
  - { name: Search, path: /, icon: search }
  - { name: Admin console, path: /admin/, icon: monitor }
variables:
  - name: FESS_PLUGINS
    group: Plugins
    default: ""
    description: >-
      Extra Fess plugins to download at start, separated by spaces, like
      fess-ds-wikipedia:15.10.0 fess-ds-git:15.10.0.
  - name: FESS_JAVA_OPTS
    group: Advanced
    default: ""
    description: >-
      Extra Java options for Fess, mainly -Dfess.config.* settings.
---

# Fess

Fess is an open-source enterprise search server from CodeLibs. It crawls
websites, file shares and databases and gives you one search page for all
of it.

## What's inside

Upstream runs Fess and its search engine as two containers. This IceStore
version puts both in one: upstream's `fess-opensearch` image (OpenSearch with
the Fess plugins) runs on 127.0.0.1 inside the container, and the Fess server
from upstream's `fess` image runs next to it. Only the Fess web port (7465)
is published.

## First start

- The first start takes two to four minutes. Give the app about 2 GB of
  free memory.
- The admin user is `admin`. Its first password is made for this install and
  shown in the CREDENTIALS banner in the app's log (it is also in
  `/DATA/AppData/fess/data/secrets.env`). Fess asks you to set a new one at
  the first sign-in.
- Keep `secrets.env`: it also holds the cipher key Fess uses for the
  passwords it saves (for example those of crawl configurations).

## Data

Everything lives in `/DATA/AppData/fess/data`: the OpenSearch index in
`opensearch/`, the dictionaries in `dictionary/` and the secrets in
`secrets.env`.
