---
screenshots: [Dashboard, Agents, Packet loss monitors, Notifications]
site: https://netrono.me
keywords: [speed test, internet speed, iperf3, librespeed, packet loss, traceroute, network monitoring, server monitoring, Speedtest Tracker]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: NETRONOME__SESSION_SECRET
    group: Server
    default: ""
    description: >-
      The secret that signs sign-in sessions. Leave it out: each install
      makes its own on first start and keeps it in the data folder as
      .session_secret. Changing it signs everyone out once.
  - name: NETRONOME__BASE_URL
    group: Server
    default: /
    description: >-
      The sub-path Netronome is served under behind a reverse proxy, like
      /netronome.
  - name: NETRONOME__CHECK_FOR_UPDATES
    group: Server
    default: "true"
    description: >-
      Set to false to stop Netronome checking GitHub for new versions.
  - name: NETRONOME__LOG_LEVEL
    group: Server
    default: info
    description: >-
      How much Netronome writes to the app log: trace, debug, info, warn or
      error.
  - name: NETRONOME__AUTH_WHITELIST
    group: Authentication
    default: ""
    description: >-
      Networks that can use Netronome without signing in, as a
      comma-separated list with no spaces, like 192.168.1.0/24.
  - name: NETRONOME__AUTH_TRUSTED_PROXIES
    group: Authentication
    default: ""
    description: >-
      Reverse proxies Netronome takes the visitor's real IP from, as a
      comma-separated list like 172.17.0.0/16.
  - name: NETRONOME__OIDC_ISSUER
    group: OIDC
    default: ""
    description: >-
      Your sign-in provider's address, like https://auth.example.com. Turns on
      OIDC sign-in.
  - name: NETRONOME__OIDC_CLIENT_ID
    group: OIDC
    default: ""
    description: >-
      The client ID from your sign-in provider.
  - name: NETRONOME__OIDC_CLIENT_SECRET
    group: OIDC
    default: ""
    description: >-
      The client secret from your sign-in provider.
  - name: NETRONOME__OIDC_REDIRECT_URL
    group: OIDC
    default: ""
    description: >-
      The address the provider sends people back to, like
      http://[ZIMAOS-IP-ADDRESS]:7330/api/auth/oidc/callback.
  - name: NETRONOME__OIDC_SCOPES
    group: OIDC
    default: openid,profile
    description: >-
      The scopes to ask the provider for, separated by commas.
  - name: NETRONOME__DB_TYPE
    group: Database
    default: sqlite
    description: >-
      Set to postgres to use your own PostgreSQL server instead of the
      built-in SQLite file. Set it before the first start: data is not moved.
  - name: NETRONOME__DB_PATH
    group: Database
    default: netronome.db
    description: >-
      The SQLite file, in the data folder.
  - name: NETRONOME__DB_HOST
    group: Database
    default: localhost
    description: >-
      Your PostgreSQL server, like 192.168.1.20.
  - name: NETRONOME__DB_PORT
    group: Database
    default: "5432"
    description: >-
      Your PostgreSQL server's port.
  - name: NETRONOME__DB_USER
    group: Database
    default: postgres
    description: >-
      The PostgreSQL user name.
  - name: NETRONOME__DB_PASSWORD
    group: Database
    default: ""
    description: >-
      The PostgreSQL password.
  - name: NETRONOME__DB_NAME
    group: Database
    default: netronome
    description: >-
      The PostgreSQL database name.
  - name: NETRONOME__DB_SSLMODE
    group: Database
    default: disable
    description: >-
      How to encrypt the PostgreSQL connection: disable, require, verify-ca or
      verify-full.
  - name: NETRONOME__SPEEDTEST_TIMEOUT
    group: Speed tests
    default: "30"
    description: >-
      Seconds before a Speedtest.net test gives up.
  - name: NETRONOME__SPEEDTEST_CONNECTIONS
    group: Speed tests
    default: "0"
    description: >-
      How many connections a Speedtest.net test uses. 0 lets it choose.
  - name: NETRONOME__IPERF_TEST_DURATION
    group: Speed tests
    default: "10"
    description: >-
      How many seconds an iperf3 test runs.
  - name: NETRONOME__IPERF_PARALLEL_CONNS
    group: Speed tests
    default: "4"
    description: >-
      How many parallel connections an iperf3 test uses.
  - name: NETRONOME__IPERF_TIMEOUT
    group: Speed tests
    default: "60"
    description: >-
      Seconds before an iperf3 test gives up.
  - name: NETRONOME__LIBRESPEED_TIMEOUT
    group: Speed tests
    default: "60"
    description: >-
      Seconds before a LibreSpeed test gives up.
  - name: NETRONOME__DEFAULT_TIME_RANGE
    group: Dashboard
    default: 1w
    description: >-
      The time range charts show first, like 1d, 1w or 1m.
  - name: NETRONOME__DEFAULT_LIMIT
    group: Dashboard
    default: "20"
    description: >-
      How many results a page of history shows.
  - name: NETRONOME__GEOIP_COUNTRY_DATABASE_PATH
    group: GeoIP
    default: ""
    description: >-
      A MaxMind GeoLite2 country file in the data folder, like
      /data/GeoLite2-Country.mmdb, to show countries in traceroutes.
  - name: NETRONOME__GEOIP_ASN_DATABASE_PATH
    group: GeoIP
    default: ""
    description: >-
      A MaxMind GeoLite2 ASN file in the data folder, like
      /data/GeoLite2-ASN.mmdb, to show network owners in traceroutes.
  - name: NETRONOME__PACKETLOSS_ENABLED
    group: Monitors
    default: "true"
    description: >-
      Set to false to turn packet loss monitors off.
  - name: NETRONOME__PACKETLOSS_MAX_CONCURRENT_MONITORS
    group: Monitors
    default: "10"
    description: >-
      How many packet loss monitors run at the same time.
  - name: NETRONOME__PACKETLOSS_MTR_ENABLE_DNS
    group: Monitors
    default: "false"
    description: >-
      Set to true to look up host names in MTR results.
  - name: NETRONOME__MONITOR_ENABLED
    group: Monitors
    default: "true"
    description: >-
      Set to false to turn agent monitoring off.
  - name: NETRONOME__TAILSCALE_ENABLED
    group: Tailscale
    default: "false"
    description: >-
      Set to true to join your tailnet and find agents on it.
  - name: NETRONOME__TAILSCALE_AUTH_KEY
    group: Tailscale
    default: ""
    description: >-
      A Tailscale auth key, so Netronome can join your tailnet by itself.
  - name: NETRONOME__TAILSCALE_HOSTNAME
    group: Tailscale
    default: ""
    description: >-
      The name Netronome uses on your tailnet.
  - name: NETRONOME__TAILSCALE_CONTROL_URL
    group: Tailscale
    default: ""
    description: >-
      A Headscale server address, if you use one instead of Tailscale.
---

# Netronome

Netronome tests your internet speed with Speedtest.net, iperf3 or LibreSpeed, on a schedule or when you ask. It also traces routes, watches packet loss and DNS resolvers, and collects system and bandwidth data from small agents on your other servers. When a value goes past a limit, it sends you a notification.

## Features

- Speed tests with Speedtest.net, iperf3 and LibreSpeed, by hand or on a schedule, with history charts
- Traceroute and MTR packet loss monitors
- DNS resolver monitoring
- Agents that send CPU, memory, disk and bandwidth data from your other servers
- Notifications to Discord, Telegram, ntfy, Gotify and more when a limit is crossed
- Optional OIDC sign-in and a public speed test page

## How to use

1. Open Netronome at `http://[ZIMAOS-IP-ADDRESS]:7330`.
2. Make your user on the first page.
3. Pick a speed test server and run your first test.
4. Add a schedule so tests run by themselves.
5. Add packet loss monitors, agents and notifications in Settings.

## Before you install

Nothing needs to be set. It is ready in a few seconds; open `http://[ZIMAOS-IP-ADDRESS]:7330` and make your user. Each install makes its own session secret on first start and keeps it in the data folder as `.session_secret`, so people stay signed in after restarts. The container runs as root so it can write its data folder and run MTR and ping. Agents for your other servers are installed separately, see [Agents](https://netrono.me/monitoring/agents/). More settings, like OIDC sign-in, a PostgreSQL database and Tailscale, are in the Variables tab; add them in the app settings.
