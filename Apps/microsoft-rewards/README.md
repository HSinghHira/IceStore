---
source: https://github.com/TheNetsky/Microsoft-Rewards-Script
screenshots: [Accounts, Sign in to Microsoft, Points and runs, Settings]
demo: https://claude.ai/artifact/5cjVJxSY6X8s5x78EbBpNG#play-15dd8cd198dd
keywords: [microsoft rewards, bing, points, automation]
services:
  - { name: Dashboard, path: /, icon: monitor }
variables:
  - name: ACCOUNT_1_EMAIL
    group: Account 1
    default: ""
    description: >-
      Only if you prefer settings to the page: your Microsoft email. Accounts added on the page replace this.
  - name: ACCOUNT_1_PASSWORD
    group: Account 1
    default: ""
    description: >-
      Only with ACCOUNT_1_EMAIL: your Microsoft password.
  - name: ACCOUNT_1_TOTP_SECRET
    group: Account 1
    default: ""
    description: >-
      Only with ACCOUNT_1_EMAIL: your authenticator secret key.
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

Runs on your server once a day and completes your Microsoft Rewards tasks, built on [Microsoft-Rewards-Script](https://github.com/TheNetsky/Microsoft-Rewards-Script). Its page walks you through six steps: add your accounts, follow each sign-in (and answer Microsoft's codes right there), see your points, change settings, get notifications on your phone with Apprise, and read the log.

## Features

- Daily Bing searches on desktop and mobile
- Daily set, punch cards, quizzes and Read to Earn
- Signs in by itself with your password and authenticator key, or with your help on the page: approve on your phone, or type a code from a text message or email
- Add one or more Microsoft accounts right on the page, no settings to edit
- Stops by itself if Microsoft warns about bot activity
- Follow each account's sign-in step by step, for the desktop and the phone browser
- Settings on the page: daily time, time zone, waits between tasks and more, no restart needed
- Notifications with Apprise (Discord, Telegram, ntfy, email and 100+ more): when the bot needs a code, when a run ends or fails, and on a Microsoft bot warning
- Its own page with a password: accounts, sign-in, points, recent runs, settings, notifications, live log with Copy, Run now and Stop

## How to use

1. Find the page password in the app's logs, in the box marked CREDENTIALS.
2. Open Microsoft Reward Claimer - Auto from your dashboard and type the password.
3. In step 1, press **Add account**, pick how it signs in, type your Microsoft email (and password and authenticator key for Automatic), and save.
4. In step 5, add an Apprise URL (like `ntfy://ntfy.sh/your-topic`) and press **Send a test**, so you hear when the bot needs a code.
5. Press **Run now**. Step 2 shows the sign-in; answer there if it asks. Then see your points in step 3.
6. After that, it runs every day at the time set in step 4.

## Before you install

- Pick the daily time in `CRON_SCHEDULE` (`0 8 * * *` is 8:00 every morning, in your time zone). You can change it later on the page; once saved there, the page's time is used.
- **The page password is made for you** and shown in the CREDENTIALS box in the app's logs (also in the config folder as `.icestore-password`). Set `DASHBOARD_PASSWORD` to choose your own.
- **Your Microsoft accounts are added on the page** at http://[ZIMAOS-IP-ADDRESS]:7145, not in settings: email, password and authenticator key. They are saved on your server only, in the config folder, and the page never shows the password or key again. Changes apply from the next run.
- Pick how each account signs in:
  - **Automatic** (recommended): password and authenticator key. Nobody has to help. The page explains how to get the key.
  - **Approve on my phone**: when the bot signs in, the page shows a number; tap the same number in the Microsoft Authenticator app.
  - **Code by text message** or **Code by email**: Microsoft sends a code and the page asks for it. Type it within 3 minutes.

  The last three need someone at the page when the bot signs in. The bot signs in twice, once as a desktop browser and once as a phone (for mobile searches and app points), so on the first run the page asks twice. With text message, Microsoft may first ask for the last 4 digits of your phone number; the page asks for those too. If the account has no phone number, the bot uses an email code instead. Microsoft remembers the sign-ins, so it doesn't ask every day.
- **Turn on notifications** (step 5) if an account signs in with a code or phone approval. The daily run happens when nobody is watching; a "needs you" message with a link to the page means you can answer in time.
- Settings saved on the page (step 4) win over the app settings and `config.json`: daily time, time zone (applies after a restart), run on start, waits between tasks, Search on Bing tries, Read to Earn, search language, bot warning and the experimental search report. Each shows the app setting it replaces.
- Per account you can also set the country, language and a proxy, under **More options**.
- Microsoft app passwords can't be used: Microsoft's web sign-in doesn't accept them.
- The IceStore image is upstream's image plus Apprise, a start script and this small page. Upstream's Control API runs inside the container only; the page uses it for you.
- More settings live in `config.json` in the app's config folder. Restart the app after you change it.

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default.

**Use at your own risk.** Microsoft's Rewards terms do not allow bots. Microsoft can remove points or close accounts.
