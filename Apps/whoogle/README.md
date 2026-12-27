---
site: https://github.com/benbusby/whoogle-search
source: https://github.com/benbusby/whoogle-search
screenshots: [Search results in light and dark]
keywords: [whoogle, search engine, google, privacy, no ads, no tracking, searxng]
variables:
  - name: WHOOGLE_USER
    group: Login
    default: ""
    description: >-
      A username to protect the page, with WHOOGLE_PASS.
  - name: WHOOGLE_PASS
    group: Login
    default: ""
    description: >-
      A password to protect the page, with WHOOGLE_USER.
  - name: WHOOGLE_CONFIG_LANGUAGE
    group: Search
    default: ""
    description: >-
      The language of the page, like lang_en.
  - name: WHOOGLE_CONFIG_COUNTRY
    group: Search
    default: ""
    description: >-
      The country for results, like countryUS.
  - name: WHOOGLE_CONFIG_THEME
    group: Search
    default: "system"
    description: >-
      light, dark or system.
  - name: WHOOGLE_CONFIG_TOR
    group: Search
    default: ""
    description: >-
      Set to 1 to send searches through Tor.
---

# Whoogle Search

Whoogle is a self-hosted, ad-free, privacy-respecting metasearch engine. It gets Google results for you without ads, AMP links, tracking or cookies, and can go through Tor.

## Features

- Google results without ads or tracking
- No JavaScript or cookies needed
- Optional Tor routing
- Themes and bangs
- Set as your browser's search engine

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8117 and search.
2. Add it as your browser's default search engine from the page.

## Before you install

Start the installation. It is ready in a few seconds. The page has no login. Set WHOOGLE_USER and WHOOGLE_PASS in the app settings to add one.
