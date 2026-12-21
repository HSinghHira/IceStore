---
site: https://yacy.net
source: https://github.com/yacy/yacy_search_server
keywords: [search engine, p2p search, web crawler, decentralized search, Google]
screenshots: [Search, Crawl start, Index browser]
services:
  - { name: Search, path: /, icon: search }
  - { name: Administration, path: /Status.html, icon: server }
---

# YaCy

YaCy is a search engine you run yourself. Crawl the websites you care about, search your own index privately, or join thousands of other YaCy peers that share their indexes with each other, with no company in the middle.

## Features

- Web search over your own index, with no tracking
- Crawl websites, intranets and file shares on a schedule
- Join the worldwide YaCy network, or keep it all private
- Search API and OpenSearch, to use YaCy from other apps
- Admin pages for crawls, index, ranking and peers

## How to use

1. Open `http://[ZIMAOS-IP-ADDRESS]:7269` to search.
2. Go to Administration and sign in as admin. The password is in the app's logs, in the box marked CREDENTIALS.
3. Pick how you want to use YaCy in the first steps, then start a crawl under Load Web Pages.

## Before you install

Leave `YACY_ADMIN_PASSWORD` blank and the app makes a random admin password on first start, instead of the `admin` / `yacy` login upstream's image comes with. It is printed in the app's logs, in the box marked CREDENTIALS, and saved in `/DATA/AppData/yacy/data/.admin_password`. A password you change later in YaCy is kept; a password typed in `YACY_ADMIN_PASSWORD` is set again on every start. Everything else, like private or shared mode, memory and crawl limits, is set on YaCy's own admin pages. The search index grows as YaCy crawls, so keep it on a disk with room. The first start takes about two minutes.
