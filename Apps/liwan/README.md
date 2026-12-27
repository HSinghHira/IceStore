---
site: https://liwan.dev/
source: https://github.com/explodingcamera/liwan
screenshots: [The dashboard in dark mode, The dashboard in light mode]
keywords: [web analytics, analytics, privacy, page views, visitors, statistics, Google Analytics, Plausible, Umami]
variables:
  - name: LIWAN_MAXMIND_ACCOUNT_ID
    group: GeoIP
    default: ""
    description: >-
      Your MaxMind account ID, to show visitors' cities. Liwan downloads
      the GeoLite2 database itself.
  - name: LIWAN_MAXMIND_LICENSE_KEY
    group: GeoIP
    default: ""
    description: >-
      Your MaxMind license key.
  - name: LIWAN_TRUSTED_PROXIES
    group: Server
    default: ""
    description: >-
      Reverse proxy addresses (IPs or CIDRs), comma separated, whose
      X-Forwarded-For Liwan trusts.
  - name: LIWAN_MCP_ENABLED
    group: Features
    default: "false"
    description: >-
      Set to true to let AI agents query your stats through Liwan's MCP
      server.
  - name: LIWAN_DUCKDB_MEMORY_LIMIT
    group: Server
    default: ""
    description: >-
      Cap the memory the stats database can use, like 512MB.
---

# Liwan

Liwan is lightweight web analytics you run yourself. Add one script tag to your sites and see page views, visitors, referrers, countries and devices on a clean dashboard, with no cookies, no raw IP addresses and no extra database to set up.

## Features

- Real-time page views, visitors, time on site and bounce rate
- Top pages, referrers, countries, browsers, systems and devices
- Custom events and UTM campaign tracking
- No tracking cookies and no raw IP addresses stored, with bot filtering
- Several sites and users, with public dashboards if you want them
- Optional sign-in with Google, Microsoft Entra ID or OpenID Connect

## How to use

1. Open the app's logs in ZimaOS and find the line with "/setup?t=".
2. Open that link, but with your ZimaOS address in place of localhost, like http://[ZIMAOS-IP-ADDRESS]:7581/setup?t=....
3. Make your admin account, then add a project and an entity (a website).
4. Copy the script tag Liwan shows into your website.

## Before you install

Set `LIWAN_BASE_URL` to `http://[ZIMAOS-IP-ADDRESS]:7581`, or the address your visitors use, so the tracking script points at the right place. After the first start, open the app's logs and find the setup link with `/setup?t=`; open it (with your ZimaOS address in place of localhost) to make the admin account. The app starts in a few seconds.
