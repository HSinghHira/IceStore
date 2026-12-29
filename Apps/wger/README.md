---
site: https://wger.de
source: https://github.com/wger-project/wger
screenshots: [Workout plan, Nutrition plan]
keywords: [workout, fitness, gym, nutrition, exercise, weight tracker, Strong]
services:
  - { name: Web App, path: /, icon: globe }
  - { name: API docs, path: /api/v2/schema/ui, icon: code }
variables:
  - name: ALLOW_REGISTRATION
    group: Sign-up and accounts
    default: "True"
    description: >-
      Set to False so nobody can make an account on the sign-up page.
  - name: ALLOW_GUEST_USERS
    group: Sign-up and accounts
    default: "True"
    description: >-
      Set to False to turn off trying wger without an account.
  - name: WGER_MAX_SESSION_LENGTH_HOURS
    group: Sign-up and accounts
    default: "5"
    description: >-
      How many hours you stay signed in.
  - name: ENABLE_EMAIL
    group: Email (SMTP)
    default: "False"
    description: >-
      Set to True to send email (password reset, sign-up). Set the
      EMAIL_ settings below too.
  - name: EMAIL_HOST
    group: Email (SMTP)
    default: ""
    description: >-
      Your mail server, like smtp.example.com.
  - name: EMAIL_PORT
    group: Email (SMTP)
    default: ""
    description: >-
      Your mail server's port, like 587.
  - name: EMAIL_HOST_USER
    group: Email (SMTP)
    default: ""
    description: >-
      The user name for your mail server.
  - name: EMAIL_HOST_PASSWORD
    group: Email (SMTP)
    default: ""
    description: >-
      The password for your mail server.
  - name: EMAIL_USE_TLS
    group: Email (SMTP)
    default: "True"
    description: >-
      Use STARTTLS (port 587). Set to False for a server without it.
  - name: EMAIL_USE_SSL
    group: Email (SMTP)
    default: "False"
    description: >-
      Set to True for SSL on connect (port 465).
  - name: FROM_EMAIL
    group: Email (SMTP)
    default: ""
    description: >-
      The sender of wger's emails. Empty uses wger Workout Manager <wger@example.com>.
  - name: SYNC_EXERCISES_ON_STARTUP
    group: Exercises and food
    default: ""
    description: >-
      Set to True to download the newest exercises from wger.de on every
      start.
  - name: DOWNLOAD_EXERCISE_IMAGES_ON_STARTUP
    group: Exercises and food
    default: ""
    description: >-
      Set to True to download exercise images from wger.de on every start.
  - name: DOWNLOAD_EXERCISE_VIDEOS_ON_STARTUP
    group: Exercises and food
    default: ""
    description: >-
      Set to True to download exercise videos from wger.de on every start.
      They need a lot of space.
  - name: LOAD_ONLINE_FIXTURES_ON_STARTUP
    group: Exercises and food
    default: ""
    description: >-
      Set to True to download the ingredient list for nutrition plans on
      start. Turn it off again once it is loaded; it takes a while.
  - name: DOWNLOAD_INGREDIENTS_FROM
    group: Exercises and food
    default: "WGER"
    description: >-
      Where ingredients you search for are looked up: WGER, OFF (Open Food
      Facts) or None.
  - name: ALLOW_UPLOAD_VIDEOS
    group: Exercises and food
    default: "True"
    description: >-
      Set to False so users can't upload exercise videos.
  - name: WGER_SOCIAL_PROVIDERS
    group: Sign in with other accounts
    default: ""
    description: >-
      Sign-in providers to turn on, separated by commas, like
      google,github,openid_connect. Set each provider up in the Django
      admin afterwards.
  - name: AUTH_PROXY_HEADER
    group: Sign in with other accounts
    default: ""
    description: >-
      The header a sign-in proxy (Authelia, Authentik) sets with the user
      name, like HTTP_X_REMOTE_USER.
  - name: AUTH_PROXY_TRUSTED_IPS
    group: Sign in with other accounts
    default: ""
    description: >-
      Addresses of that proxy, separated by commas.
  - name: AUTH_PROXY_CREATE_UNKNOWN_USER
    group: Sign in with other accounts
    default: "False"
    description: >-
      Set to True to make an account for a new user the proxy signs in.
  - name: CSRF_TRUSTED_ORIGINS
    group: Server
    default: ""
    description: >-
      Extra addresses wger is opened at, separated by commas. Empty uses
      SITE_URL plus localhost.
  - name: X_FORWARDED_PROTO_HEADER_SET
    group: Server
    default: "False"
    description: >-
      Set to True behind an https reverse proxy that sends
      X-Forwarded-Proto.
  - name: TIME_ZONE
    group: Server
    default: ""
    description: >-
      wger's time zone, like Europe/Berlin. Empty follows TZ.
  - name: SECRET_KEY
    group: Server
    default: ""
    description: >-
      Django's secret key. Empty uses the one made on the first start; a
      new one signs everyone out.
  - name: JWT_PRIVATE_KEY
    group: Server
    default: ""
    description: >-
      The JWT signing key for the mobile app and API. Empty uses the pair
      made on the first start. Set JWT_PUBLIC_KEY with it.
  - name: JWT_PUBLIC_KEY
    group: Server
    default: ""
    description: >-
      The matching public key. Empty uses the one made on the first start.
  - name: LOG_LEVEL_PYTHON
    group: Logs
    default: "INFO"
    description: >-
      How much the app logs: DEBUG, INFO, WARNING or ERROR.
---

# wger

wger (pronounced "veger") is a free workout manager. Plan your routines, log every set, track what you eat and watch your body weight over time, in the browser or with the wger mobile app. nginx and an SQLite database run inside the one app.

## Features

- Workout routines with sets, reps, weights and rest times
- Workout log with progress charts
- Exercise database with muscles, equipment and images
- Nutrition plans and meal tracking with ingredient data
- Body weight and measurement tracking
- REST API and Android and iOS apps

## How to use

1. Open `http://[ZIMAOS-IP-ADDRESS]:7273` and sign in as `admin` with the password from the app's logs (CREDENTIALS box).
2. Create your own user under Register, or keep using admin.
3. Build a routine from the exercise list and log your first workout.

## Before you install

**You must set `SITE_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7273`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7273`. Exercise images, uploads and email links use it.

Upstream's admin / adminadmin login is replaced: the app makes a random admin password on the first start and shows it in the app's logs, in the box marked CREDENTIALS (or set `WGER_ADMIN_PASSWORD`). It also makes the secret key and the JWT keys for the mobile app, and keeps them in `/DATA/AppData/wger/data/icestore`. Back up the whole `data` folder.

The exercise list comes with the app. Exercise images, videos and the ingredient list for nutrition plans are downloaded from wger.de only when you turn them on (Variables tab). To use the mobile app, add your server address `http://[ZIMAOS-IP-ADDRESS]:7273` on its sign-in screen. Email, sign-up rules and sign-in providers are in the Variables tab too; add them in the app settings. The first start takes a few minutes.
