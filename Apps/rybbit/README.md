---
site: https://rybbit.com
source: https://github.com/rybbit-io/rybbit
screenshots: [User profile, Goals, Funnel editor]
keywords: [analytics, web analytics, privacy, session replay, funnels, Google Analytics, Plausible, Umami]
services:
  - { name: Dashboard, path: /, icon: globe }
  - { name: Tracking API, path: /api, icon: server }
variables:
  - name: DISABLE_SIGNUP
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true after you made your account, so nobody else can sign up.
      Invite people from your organization instead.
  - name: CLUSTER_WORKERS
    group: Server
    default: "2"
    description: >-
      How many backend processes handle tracking and the dashboard. Use more
      on busy sites with many CPU cores.
  - name: DASHBOARD_CACHE_TTL_SECONDS
    group: Server
    default: "30"
    description: >-
      How many seconds dashboard numbers are cached.
  - name: LITE_DASHBOARD
    group: Server
    default: "false"
    description: >-
      Set to true for a lighter dashboard on slow machines.
  - name: DISABLE_TELEMETRY
    group: Server
    default: "false"
    description: >-
      Set to true to stop sending anonymous usage counts to the Rybbit team.
  - name: LOG_LEVEL
    group: Server
    default: "info"
    description: >-
      How much the backend writes to the log: error, warn, info or debug.
  - name: MAPBOX_TOKEN
    group: Maps and AI
    default: ""
    description: >-
      A Mapbox token, for the globe and the detailed visitor map.
  - name: OPENROUTER_API_KEY
    group: Maps and AI
    default: ""
    description: >-
      An OpenRouter API key, for AI summaries and reports.
  - name: OPENROUTER_MODEL
    group: Maps and AI
    default: ""
    description: >-
      The OpenRouter model to use, like openai/gpt-4o-mini.
  - name: RESEND_API_KEY
    group: Email
    default: ""
    description: >-
      A Resend API key, to send invitation, password reset and report emails.
  - name: GOOGLE_CLIENT_ID
    group: Sign-in providers
    default: ""
    description: >-
      Google OAuth client ID, for signing in with Google.
  - name: GOOGLE_CLIENT_SECRET
    group: Sign-in providers
    default: ""
    description: >-
      Google OAuth client secret.
  - name: GITHUB_CLIENT_ID
    group: Sign-in providers
    default: ""
    description: >-
      GitHub OAuth client ID, for signing in with GitHub.
  - name: GITHUB_CLIENT_SECRET
    group: Sign-in providers
    default: ""
    description: >-
      GitHub OAuth client secret.
  - name: SESSION_REPLAY_MAX_MB_PER_SESSION
    group: Tracking
    default: ""
    description: >-
      The most session replay data kept for one visit, in MB.
  - name: BETTER_AUTH_SECRET
    group: Server
    default: ""
    description: >-
      The key that signs sign-ins. It is made on first start and kept in
      /data/state/secrets.env. Only set it to use your own; changing it signs
      everyone out.
---

# Rybbit

Rybbit is web and product analytics you host yourself. It shows visitors, pages, sources, countries and devices without cookies, plus sessions, funnels, goals, journeys, retention, web vitals and session replay. This is Rybbit in a single container, with PostgreSQL, ClickHouse and Redis inside, one port and one data folder. Secret keys are made for you on first start.

## Features

- Real-time web analytics with no cookie banner needed
- Sessions, user profiles and user journeys
- Funnels, goals, retention and custom events
- Session replay, web vitals and error tracking
- Many sites and organizations, with roles and invitations
- Public dashboards, an API and a 2 KB tracking script

## How to use

1. Open Rybbit from your dashboard.
2. Sign up. The first account becomes the admin.
3. Add a site, then put the tracking snippet it shows on your website.

## Before you install

Rybbit opens at any address, so `PUBLIC_URL` is optional: set it to `http://[ZIMAOS-IP-ADDRESS]:7573` with your ZimaOS IP (or your https address) so invitation and email links point at the right place. The first person to sign up becomes the admin; set `DISABLE_SIGNUP=true` afterwards. The first start takes a few minutes while ClickHouse and the databases are set up, and Rybbit wants about 2 GB of memory.

The websites you track must be able to reach the tracking script, so for public websites put Rybbit behind a reverse proxy or tunnel with your domain and set `PUBLIC_URL=https://analytics.example.com`.
