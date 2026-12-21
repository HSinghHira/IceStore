---
source: https://github.com/P-Adamiec/free-games-claimer-remaster
keywords: [free games, epic games, steam, gog, gaming, automation]
screenshots: [Stores, Store sign-in, Claimed games, Log]
services:
  - { name: Setup page, path: "/", icon: monitor }
variables:
  - name: DASHBOARD_PASSWORD
    group: Setup page
    default: ""
    description: >-
      Password for the setup page. Empty uses the one made on the first start (CREDENTIALS box).
  - name: VNC_PASSWORD
    group: Setup page
    default: ""
    description: >-
      Password of the browser view inside the page. The page fills it in, so nobody types it. Empty uses one made on the first start. Only the first 8 characters count.
  - name: SCHEDULER_HOURS
    group: Schedule
    default: "12"
    description: >-
      Hours between claim runs. 0 turns interval runs off, so only the fixed times are used.
  - name: SCHEDULER_FIXED_TIMES
    group: Schedule
    default: ""
    description: >-
      Daily run times in 24-hour format, separated by commas, like 09:00,21:00.
  - name: RUN_ON_STARTUP
    group: Schedule
    default: "true"
    description: >-
      false skips the claim run when the app starts.
  - name: RESET_DB_GAMES
    group: Schedule
    default: "false"
    description: >-
      true forgets the claims of the last 7 days on every start, so they are checked again. Turn it off afterwards.
  - name: EMAIL
    group: Sign-in for every store
    default: ""
    description: >-
      Email used for any store that has no email of its own below.
  - name: PASSWORD
    group: Sign-in for every store
    default: ""
    description: >-
      Password used for any store that has no password of its own below.
  - name: EG_EMAIL
    group: Epic Games
    default: ""
    description: >-
      Epic Games email. Leave it out to sign in yourself in the browser view.
  - name: EG_PASSWORD
    group: Epic Games
    default: ""
    description: >-
      Epic Games password.
  - name: EG_OTP_KEY
    group: Epic Games
    default: ""
    description: >-
      Epic authenticator key, so two-step sign-in needs nobody. Epic Account, Password and Security, authenticator app, manual entry key.
  - name: EG_OTP_CODES
    group: Epic Games
    default: ""
    description: >-
      Epic backup codes, separated by commas. Each is used once.
  - name: EG_PARENTALPIN
    group: Epic Games
    default: ""
    description: >-
      Your Epic parental controls PIN, if you have one.
  - name: EG_MOBILE
    group: Epic Games
    default: "true"
    description: >-
      false skips the free mobile games.
  - name: EG_MOBILE_PLATFORMS
    group: Epic Games
    default: "android,ios"
    description: >-
      Which mobile platforms to claim for.
  - name: EG_CLAIM_DLC
    group: Epic Games
    default: "true"
    description: >-
      false skips free add-ons (DLC).
  - name: STEAM_USERNAME
    group: Steam
    default: ""
    description: >-
      Steam username.
  - name: STEAM_PASSWORD
    group: Steam
    default: ""
    description: >-
      Steam password.
  - name: STEAM_CLAIM_DLC
    group: Steam
    default: "true"
    description: >-
      false skips free add-ons (DLC).
  - name: STEAM_SEARCH
    group: Steam
    default: "true"
    description: >-
      false stops searching the Steam store for free games.
  - name: GOG_EMAIL
    group: GOG
    default: ""
    description: >-
      GOG email.
  - name: GOG_PASSWORD
    group: GOG
    default: ""
    description: >-
      GOG password.
  - name: GOG_OTP_KEY
    group: GOG
    default: ""
    description: >-
      GOG authenticator key.
  - name: GOG_OTP_CODES
    group: GOG
    default: ""
    description: >-
      GOG backup codes, separated by commas.
  - name: GOG_NEWSLETTER
    group: GOG
    default: "false"
    description: >-
      true keeps the newsletter a claim signs you up for.
  - name: GOG_FORCE_REDEEM
    group: GOG
    default: "false"
    description: >-
      true tries to redeem again even when the game looks claimed.
  - name: PG_EMAIL
    group: Prime Gaming (Amazon)
    default: ""
    description: >-
      Amazon email. Only used when prime is in STORES.
  - name: PG_PASSWORD
    group: Prime Gaming (Amazon)
    default: ""
    description: >-
      Amazon password.
  - name: PG_OTP_KEY
    group: Prime Gaming (Amazon)
    default: ""
    description: >-
      Amazon authenticator key.
  - name: PG_FORCE_CHECK_COLLECTED
    group: Prime Gaming (Amazon)
    default: "false"
    description: >-
      true checks games already collected again.
  - name: LG_EMAIL
    group: Prime Gaming (Amazon)
    default: ""
    description: >-
      Email for Legacy Games codes from Prime Gaming.
  - name: LG_PASSWORD
    group: Prime Gaming (Amazon)
    default: ""
    description: >-
      Legacy Games password.
  - name: MS_EMAIL
    group: Microsoft Store
    default: ""
    description: >-
      Microsoft account email.
  - name: MS_PASSWORD
    group: Microsoft Store
    default: ""
    description: >-
      Microsoft account password.
  - name: MS_OTP_KEY
    group: Microsoft Store
    default: ""
    description: >-
      Microsoft authenticator key.
  - name: MS_CLAIM_DLC
    group: Microsoft Store
    default: "true"
    description: >-
      false skips free add-ons (DLC).
  - name: MS_FORCE_REDEEM
    group: Microsoft Store
    default: "false"
    description: >-
      true tries to redeem again even when the game looks claimed.
  - name: UBI_EMAIL
    group: Other stores
    default: ""
    description: >-
      Ubisoft email.
  - name: UBI_PASSWORD
    group: Other stores
    default: ""
    description: >-
      Ubisoft password.
  - name: UBI_OTP_KEY
    group: Other stores
    default: ""
    description: >-
      Ubisoft authenticator key.
  - name: FAB_ACCEPT_EULA
    group: Other stores
    default: "true"
    description: >-
      Fab uses your Epic sign-in. false stops it accepting a product's license for you.
  - name: UNITY_EMAIL
    group: Other stores
    default: ""
    description: >-
      Unity email. Unity needs a billing address on the account.
  - name: UNITY_PASSWORD
    group: Other stores
    default: ""
    description: >-
      Unity password.
  - name: UNITY_ACCEPT_TOS
    group: Other stores
    default: "true"
    description: >-
      false stops it accepting Unity's terms for you.
  - name: ITCHIO_EMAIL
    group: Other stores
    default: ""
    description: >-
      itch.io email.
  - name: ITCHIO_PASSWORD
    group: Other stores
    default: ""
    description: >-
      itch.io password.
  - name: ITCHIO_OTP_KEY
    group: Other stores
    default: ""
    description: >-
      itch.io authenticator key.
  - name: ITCHIO_OTP_CODES
    group: Other stores
    default: ""
    description: >-
      itch.io backup codes, separated by commas.
  - name: INDIEGALA_EMAIL
    group: Other stores
    default: ""
    description: >-
      IndieGala email.
  - name: INDIEGALA_PASSWORD
    group: Other stores
    default: ""
    description: >-
      IndieGala password.
  - name: FANATICAL_EMAIL
    group: Other stores
    default: ""
    description: >-
      Fanatical email.
  - name: FANATICAL_PASSWORD
    group: Other stores
    default: ""
    description: >-
      Fanatical password.
  - name: FANATICAL_OTP_KEY
    group: Other stores
    default: ""
    description: >-
      Fanatical authenticator key.
  - name: FANATICAL_NEWSLETTER
    group: Other stores
    default: "false"
    description: >-
      true keeps the newsletter a claim signs you up for.
  - name: AE_EMAIL
    group: Other stores
    default: ""
    description: >-
      AliExpress email.
  - name: AE_PASSWORD
    group: Other stores
    default: ""
    description: >-
      AliExpress password.
  - name: AE_MIN_COINS
    group: Other stores
    default: "2"
    description: >-
      Fewest coins worth collecting on AliExpress.
  - name: DISCORD_WEBHOOK
    group: Notifications
    default: ""
    description: >-
      A Discord webhook address, as well as or instead of NOTIFY.
  - name: NOTIFY_SUMMARY
    group: Notifications
    default: "true"
    description: >-
      false stops the report after each run.
  - name: NOTIFY_ERRORS
    group: Notifications
    default: "true"
    description: >-
      false stops messages about errors.
  - name: NOTIFY_CLAIM_FAILS
    group: Notifications
    default: "true"
    description: >-
      false stops messages about games it could not claim.
  - name: NOTIFY_ALREADY_CLAIMED
    group: Notifications
    default: "false"
    description: >-
      true also reports games you already had.
  - name: NOTIFY_LOGIN_REQUEST
    group: Notifications
    default: "true"
    description: >-
      false stops messages asking you to sign in.
  - name: NOTIFY_UPDATES
    group: Notifications
    default: "true"
    description: >-
      false stops the message about a new release (checked at most once a day).
  - name: NOTIFY_SKIP_STORES
    group: Notifications
    default: ""
    description: >-
      Stores to keep quiet about, separated by commas, like ae,ms.
  - name: NOTIFY_TEST
    group: Notifications
    default: "false"
    description: >-
      true sends a test message when the app starts.
  - name: WIDTH
    group: Browser and logs
    default: "1280"
    description: >-
      Width of the browser view, in pixels.
  - name: HEIGHT
    group: Browser and logs
    default: "720"
    description: >-
      Height of the browser view, in pixels.
  - name: BROWSER_TIMEZONE
    group: Browser and logs
    default: "auto"
    description: >-
      The time zone the browser shows sites: auto, off, or a name like Europe/Berlin.
  - name: DRYRUN
    group: Browser and logs
    default: "false"
    description: >-
      true only looks for free games and reports them, without claiming.
  - name: DEBUG
    group: Browser and logs
    default: "true"
    description: >-
      false makes the log shorter.
  - name: DEBUG_SCREENSHOTS
    group: Browser and logs
    default: "false"
    description: >-
      true sends a screenshot with each failure to Discord and services that take pictures.
---

# Free Games Claimer - Auto

Runs on your server and adds free games to your store accounts by itself, built on [free-games-claimer-remaster](https://github.com/P-Adamiec/free-games-claimer-remaster). A real browser does the work. Everything is set up on one page: store sign-ins, the browser view, the schedule and notifications.

## Features

- Epic Games weekly free games, including the free mobile games
- Steam, GOG, Prime Gaming, Microsoft Store, Ubisoft, IndieGala, itch.io and more
- A setup page on port 7144 with one password: switch stores on and off, add each store's sign-in, set the schedule and notifications, no app settings needed
- Browser view on the same page for signing in and solving the odd captcha
- Runs every 12 hours by default, or at fixed times you choose
- Reports and sign-in requests sent to Telegram, Discord, ntfy and others
- Claimed games and the log on the page; sign-ins and history saved in the app's data folder

## How to use

1. Find the password in the app's logs, in the box marked CREDENTIALS.
2. Open Free Games Claimer - Auto from your dashboard and type the password.
3. **Step 1, Stores:** switch on the stores you use. Press a store to type its email, password and, if it has one, authenticator key, so the bot signs in by itself.
4. Press **Run now**. Stores with no password open in **step 2, the browser view**; sign in there once. The top of the page says when a store needs you.
5. **Steps 3 and 4:** change the run times, and add an [Apprise URL](https://github.com/caronc/apprise#supported-notifications) for messages on your phone, then press Send a test.
6. **Steps 5 and 6** show the games claimed and the log.

## Before you install

- Nothing has to be set before you install: stores, sign-ins, run times and notifications are all on the setup page. Its password is made for you and shown in the CREDENTIALS box in the app's logs (also in the data folder as `.icestore-password`); set `DASHBOARD_PASSWORD` to choose your own.
- For messages on your phone, replace [ZIMAOS-IP-ADDRESS] in `VNC_URL` (or in "This page's address" in step 4) with your ZimaOS IP, like `http://192.168.1.20:7144`, so the links in them open the page.
- Settings saved on the page win over the app settings. Saving restarts the bot with them, or waits until a claim run ends. Store passwords and keys are saved in the app's data folder and never shown on the page again.
- The browser view (noVNC) is reached only through the page, after its password. The bot waits 30 minutes (`VNC_LOGIN_TIMEOUT`) each time it needs you there.
- The IceStore image is upstream's image plus the setup page and a start script that makes its passwords; upstream leaves the browser view open to anyone when no password is set.
- Store logos come from [Simple Icons](https://simpleicons.org) and the stores' own sites, and only name each store.

Every setting is also listed in the Variables tab and still works as an app setting, for anyone who prefers that.

The setup page is at http://[ZIMAOS-IP-ADDRESS]:7144.
