---
site: https://yourls.org/
source: https://github.com/YOURLS/YOURLS
keywords: [url shortener, short links, links, analytics, Bitly]
screenshots: [Link statistics]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: YOURLS_PASS
    group: Sign-in
    default: ""
    description: >-
      The admin password. Empty makes one for you (shown in the
      logs).
  - name: YOURLS_PRIVATE
    group: General
    default: "true"
    description: >-
      Set false to let anyone make short links without signing in.
  - name: YOURLS_UNIQUE_URLS
    group: General
    default: "true"
    description: >-
      Set false to allow several short links for the same long link.
  - name: YOURLS_COOKIEKEY
    group: Advanced
    default: ""
    description: >-
      Key for the sign-in cookie. Empty lets YOURLS make one.
  - name: YOURLS_DB_PREFIX
    group: Advanced
    default: "yourls_"
    description: >-
      Table name prefix.
---

# YOURLS

YOURLS (Your Own URL Shortener) makes short links on your own domain, like example.com/promo. See clicks, referrers and countries for every link, use the bookmarklets and API, and add features with plugins. MariaDB is built in, so it is one container with nothing else to set up.

## Features

- Short links with your own words or random codes
- Click stats, referrers and countries
- Bookmarklets and a full API
- Hundreds of plugins
- Private (password) or public link creation

## How to use

1. Replace [ZIMAOS-IP-ADDRESS] in YOURLS_SITE with your ZimaOS IP or short domain.
2. Open /admin, click Install YOURLS, then sign in with the login from the logs.
3. Shorten your first link.

## Before you install

Set YOURLS_SITE to the address your short links should use (your ZimaOS IP and port, or your short domain). It can't be changed easily later.

After the first start, open /admin and click Install YOURLS, then sign in with the user name and password from the app's logs.
