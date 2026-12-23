---
site: https://github.com/noandrea/geo2tz
source: https://github.com/noandrea/geo2tz
keywords: [time zone, geolocation, API, coordinates, offline, IANA, maps]
services:
  - { name: API, path: /tz/51.4778/0, icon: code }
variables:
  - name: GEO2TZ_WEB_AUTH_TOKEN_PARAM_NAME
    group: Security
    default: "t"
    description: >-
      The query name that carries the token.
---

# Geo2Tz

Geo2Tz answers one question fast and privately: which time zone is this place in? Ask http://[ZIMAOS-IP-ADDRESS]:7938/tz/51.4778/0 and it answers Europe/London. It works fully offline from a built-in copy of the world's time zone borders (land and sea), so no coordinates ever leave your network and there are no API keys or limits.

## Features

- Latitude and longitude in, IANA time zone out
- Fully offline, nothing leaves your network
- Land and ocean time zones
- Sub-millisecond answers
- Optional token so only your apps can use it

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:7938/tz/51.4778/0 in a browser to try it.
2. Call /tz/<latitude>/<longitude> from your apps and read the tz field of the answer.
3. Set GEO2TZ_WEB_AUTH_TOKEN_VALUE to require ?t=<token> on every request.

## Before you install

Geo2Tz is an API with no web page: ask `http://[ZIMAOS-IP-ADDRESS]:7938/tz/<latitude>/<longitude>` and it answers with JSON like `{"tz":"Europe/London"}`. The root address `/` answers Not Found, which is normal. It is open to your whole network unless you set `GEO2TZ_WEB_AUTH_TOKEN_VALUE`. Upstream's image is built for amd64 only.
