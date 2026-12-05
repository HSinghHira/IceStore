---
source: https://github.com/TheNetsky/Microsoft-Rewards-Script
services:
  - { name: Dashboard, path: /, icon: monitor }
variables:
  - name: ACCOUNT_1_RECOVERY_EMAIL
    group: Account 1
    default: ""
    description: >-
      Recovery email, used when Microsoft asks you to confirm it.
  - name: ACCOUNT_1_GEO_LOCALE
    group: Account 1
    default: "auto"
    description: >-
      Two-letter country code like NZ or US. auto finds it from your Microsoft profile.
  - name: ACCOUNT_1_LANG_CODE
    group: Account 1
    default: "en"
    description: >-
      Language for the browser, like en, nl or pt-BR.
  - name: ACCOUNT_1_PROXY_URL
    group: Account 1
    default: ""
    description: >-
      A proxy for this account's browser (HTTP, HTTPS, SOCKS4 or SOCKS5).
  - name: ACCOUNT_1_PROXY_PORT
    group: Account 1
    default: "0"
    description: >-
      The proxy's port, if it is not in ACCOUNT_1_PROXY_URL.
  - name: ACCOUNT_1_PROXY_USERNAME
    group: Account 1
    default: ""
    description: >-
      Proxy user name.
  - name: ACCOUNT_1_PROXY_PASSWORD
    group: Account 1
    default: ""
    description: >-
      Proxy password.
  - name: ACCOUNT_1_PROXY_HTTP
    group: Account 1
    default: "false"
    description: >-
      true sends the script's own web requests through the proxy too.
  - name: ACCOUNT_1_SAVE_FINGERPRINT_DESKTOP
    group: Account 1
    default: "true"
    description: >-
      false makes a new desktop browser identity each run.
  - name: ACCOUNT_1_SAVE_FINGERPRINT_MOBILE
    group: Account 1
    default: "true"
    description: >-
      false makes a new mobile browser identity each run.
  - name: ACCOUNT_2_EMAIL
    group: More accounts
    default: ""
    description: >-
      A second Microsoft account. Add ACCOUNT_2_PASSWORD, ACCOUNT_2_TOTP_SECRET and the other ACCOUNT_2_ settings the same way as account 1; ACCOUNT_3_ and up work too.
  - name: ACCOUNT_2_PASSWORD
    group: More accounts
    default: ""
    description: >-
      The second account's password.
  - name: ACCOUNT_2_TOTP_SECRET
    group: More accounts
    default: ""
    description: >-
      The second account's authenticator secret.
  - name: SKIP_RANDOM_SLEEP
    group: Schedule
    default: "false"
    description: >-
      true skips the random wait before each scheduled run.
  - name: MIN_SLEEP_MINUTES
    group: Schedule
    default: "5"
    description: >-
      Shortest random wait before a scheduled run, in minutes.
  - name: MAX_SLEEP_MINUTES
    group: Schedule
    default: "50"
    description: >-
      Longest random wait before a scheduled run, in minutes.
  - name: STUCK_PROCESS_TIMEOUT_HOURS
    group: Schedule
    default: "8"
    description: >-
      Hours before a run that is still going counts as stuck and is stopped.
  - name: CONFIG_REWARDS_MODE
    group: Tasks
    default: "browser"
    description: >-
      How tasks are done: browser, or api for direct requests.
  - name: CONFIG_CONTINUE_ON_BOT_WARNING
    group: Tasks
    default: "false"
    description: >-
      Keep false. The bot stops when Microsoft warns about bot activity.
  - name: CONFIG_ENSURE_STREAK_PROTECTION
    group: Tasks
    default: "true"
    description: >-
      false stops it turning on streak protection.
  - name: CONFIG_AUTO_CLAIM_PUNCHCARD_REWARDS
    group: Tasks
    default: "false"
    description: >-
      true claims punch card rewards for you.
  - name: CONFIG_SKIP_NON_POINT_TASKS
    group: Tasks
    default: "true"
    description: >-
      false also does tasks that give no points.
  - name: CONFIG_WORKER_READ_TO_EARN
    group: Tasks
    default: "true"
    description: >-
      false skips Read to Earn.
  - name: CONFIG_TASK_DELAY_MIN
    group: Tasks
    default: "15sec"
    description: >-
      Shortest wait between tasks.
  - name: CONFIG_TASK_DELAY_MAX
    group: Tasks
    default: "30sec"
    description: >-
      Longest wait between tasks.
  - name: CONFIG_ACCOUNT_DELAY_MIN
    group: Tasks
    default: "1min"
    description: >-
      Shortest wait between accounts.
  - name: CONFIG_ACCOUNT_DELAY_MAX
    group: Tasks
    default: "3min"
    description: >-
      Longest wait between accounts.
  - name: CONFIG_CLUSTERS
    group: Tasks
    default: "1"
    description: >-
      How many accounts run at the same time.
  - name: CONFIG_SEARCH_PARALLEL
    group: Searches
    default: "true"
    description: >-
      false does desktop and mobile searches one after the other.
  - name: CONFIG_SEARCH_ON_BING_MAX_ATTEMPTS
    group: Searches
    default: "3"
    description: >-
      Tries for each Explore on Bing task.
  - name: CONFIG_SEARCH_USE_ACCOUNT_LOCALE
    group: Searches
    default: "true"
    description: >-
      true picks search words in your account's language; false uses English (US).
  - name: DASHBOARD_PASSWORD
    group: Dashboard
    default: ""
    description: >-
      The dashboard password. Empty uses the one made on the first start (CREDENTIALS box in the app's logs).
  - name: CONFIG_DEBUG_LOGS
    group: Logs
    default: "false"
    description: >-
      true writes much more to the log.
  - name: CONFIG_ERROR_DIAGNOSTICS
    group: Logs
    default: "false"
    description: >-
      true saves screenshots and page copies in the diagnostics folder when something fails.
  - name: CONFIG_AUTO_SYNC
    group: Logs
    default: "false"
    description: >-
      true adds settings from new releases to config.json on start.
---

# Microsoft Reward Claimer - Auto

Runs on your server once a day and completes your Microsoft Rewards tasks, built on [Microsoft-Rewards-Script](https://github.com/TheNetsky/Microsoft-Rewards-Script). A simple dashboard shows your points, the last runs and the log, with a Run now button.

## Features

- Daily Bing searches on desktop and mobile
- Daily set, punch cards, quizzes and Read to Earn
- Signs in with your password and authenticator secret, so nobody needs to be there
- Several accounts: add ACCOUNT_2_EMAIL and so on
- Stops by itself if Microsoft warns about bot activity
- Dashboard with its own password: points per account, recent runs, live log, Run now and Stop

## How to use

1. Install with your Microsoft email, password and authenticator secret.
2. Find the dashboard password in the app's logs, in the box marked CREDENTIALS.
3. Open Microsoft Reward Claimer - Auto from your dashboard and type the password.
4. The first run starts right away. Watch it and see your points there.
5. After that, it runs every day at the time you set. Press Run now any time.
6. Change more settings later in the app settings, or in `config.json` in the app's config folder.

## Before you install

- **Set `ACCOUNT_1_EMAIL`** (it starts as `CHANGEME`), `ACCOUNT_1_PASSWORD` and `ACCOUNT_1_TOTP_SECRET`. Without the authenticator secret you must approve each sign-in on your phone, and Microsoft may ask for a code sent to your email, which the bot cannot read (the dashboard then says so). If your account has no password (Microsoft's passwordless accounts), add a password and an authenticator app in your Microsoft account security settings first.
- Pick the daily time in `CRON_SCHEDULE` (cron format; `0 8 * * *` is 8:00 every morning, in your time zone).
- **The dashboard password is made for you** and shown in the CREDENTIALS box in the app's logs (also in the config folder as `.icestore-password`). Set `DASHBOARD_PASSWORD` to choose your own.
- The dashboard is at http://[ZIMAOS-IP-ADDRESS]:7145: points per account, recent runs, the live log, and Run now / Stop buttons.
- The IceStore image is upstream's image plus a start script and this small dashboard. Upstream's Control API runs inside the container only; the dashboard uses it for you, so there is no token to handle.
- More settings live in `config.json` in the app's config folder. Restart the app after you change it.

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default.

**Use at your own risk.** Microsoft's Rewards terms do not allow bots. Microsoft can remove points or close accounts.
