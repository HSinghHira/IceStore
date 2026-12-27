---
site: https://github.com/FlareSolverr/FlareSolverr
source: https://github.com/FlareSolverr/FlareSolverr
keywords: [flaresolverr, cloudflare, prowlarr, jackett, proxy, indexers]
variables:
  - name: CAPTCHA_SOLVER
    group: Advanced
    default: "none"
    description: >-
      The captcha solver to use. Leave it as none.
  - name: LANG
    group: Advanced
    default: "en_GB"
    description: >-
      The browser language.
---

# FlareSolverr

FlareSolverr is a small proxy server that opens pages in a real, hidden browser to get past Cloudflare and DDoS-Guard checks. Indexer apps such as Prowlarr and Jackett send their requests through it.

## Features

- Gets past Cloudflare and DDoS-Guard pages
- Works with Prowlarr, Jackett and others
- Keeps browser sessions
- Simple JSON API
- No setup needed

## How to use

1. Install it and leave it running.
2. In Prowlarr, add an indexer proxy of type FlareSolverr with the address http://[ZIMAOS-IP-ADDRESS]:8251.
3. Tag the indexers that need it.

## Before you install

There is no web page to use. Opening http://[ZIMAOS-IP-ADDRESS]:8251 only shows a short status line. Add http://[ZIMAOS-IP-ADDRESS]:8251 in Prowlarr or Jackett as the FlareSolverr address.
