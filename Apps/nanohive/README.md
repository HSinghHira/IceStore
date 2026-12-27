---
name: NanoHive
site: https://github.com/rodzalendo/nanohive-abs-theme
source: https://github.com/rodzalendo/nanohive-abs-theme
screenshots: [Home, Book page, Series]
keywords: [audiobooks, audiobookshelf theme, book ratings, reviews, reading stats, ebook reader, Goodreads, StoryGraph]
variables:
  - name: NH_APP_NAME
    group: Look
    default: ""
    description: >-
      A name to show instead of "audiobookshelf" in the top bar, like My Library. No quotes or backslashes.
  - name: NH_SHOW_LOGO_TEXT
    group: Look
    default: "true"
    description: >-
      Set to false to show only the logo, without the app name beside it.
  - name: NH_LOGO_URL
    group: Look
    default: ""
    description: >-
      Address of your own logo, or /_nh/logo.png for a logo.png you put in the app's data folder. Admins can also upload one in the settings.
  - name: NH_COLORIZE_LOGO
    group: Look
    default: "false"
    description: >-
      Set to true to tint the logo with the accent colour.
  - name: NH_ACCENT_COLOR
    group: Look
    default: "#e0c27a"
    description: >-
      The accent colour, as a hex colour like #e0c27a.
  - name: NH_BASE_THEME
    group: Look
    default: "warm"
    description: >-
      The base theme: warm, slate, black, navy, mocha, pine, plum, crimson, ocean, sand, steel or wine.
  - name: NH_FOUC_BG
    group: Look
    default: "#181512"
    description: >-
      Background shown for a moment before the theme loads. Match it to your base theme (slate #111625, black #080808, navy #0a111a, mocha #231c18, pine #121a15, plum #1a1320, crimson #1d1212, ocean #0b1618, sand #1c1814, steel #13171c, wine #1a1014).
  - name: NH_MAIN_FONT
    group: Look
    default: "Merriweather"
    description: >-
      The main font. Any font from the theme's settings panel works.
  - name: NH_FONT_SCALE
    group: Look
    default: "1.0"
    description: >-
      Makes all text bigger or smaller, like 1.1 for a little bigger.
  - name: NH_SHOW_HERO_CAROUSEL
    group: Home page
    default: "true"
    description: >-
      Set to false to hide the big slideshow of books you are listening to.
  - name: NH_CAROUSEL_TIMING
    group: Home page
    default: "15"
    description: >-
      Seconds each slide shows. 0 stops the slides moving by themselves.
  - name: NH_SHOW_RECENT_SERIES
    group: Home page
    default: "true"
    description: >-
      Set to false to hide the bigger Recent Series shelf.
  - name: NH_RECENT_SERIES_COUNT
    group: Home page
    default: "12"
    description: >-
      How many series the Recent Series shelf shows.
  - name: NH_CUSTOM_SERIES_CARDS
    group: Home page
    default: "true"
    description: >-
      Set to false to use Audiobookshelf's own series cards instead of the stacked covers.
  - name: NH_SHOW_RATINGS
    group: Ratings and sharing
    default: "true"
    description: >-
      Set to false to turn book ratings off.
  - name: NH_SOCIAL
    group: Ratings and sharing
    default: ""
    description: >-
      Set to false to turn off every sharing feature (ranking, who is reading). Leave it out to let the admin decide in the Social card.
  - name: NH_GOODREADS_UPSTREAM
    group: Ratings and sharing
    default: ""
    description: >-
      Address of the abs-tract ratings helper (ghcr.io/rodzalendo/abs-tract-ratings) for Goodreads scores, like http://192.168.1.20:5555/goodreads. No slash at the end.
  - name: NH_RESOLVER
    group: Network
    default: ""
    description: >-
      DNS servers for reaching the ratings helper by name. Normally found by itself; set it only if the helper can't be found.
  - name: NH_PROXY_BUFFER_SIZE
    group: Network
    default: "16k"
    description: >-
      Raise it, like 32k, if sign-in through OIDC fails with a 502 error.
---

# NanoHive

NanoHive puts a warm, modern look on Audiobookshelf for everyone who uses it. It sits in front of your Audiobookshelf as a small web proxy and adds the theme to the pages on the way through. Your Audiobookshelf itself is never changed: open its old port and it looks the same as before. You need Audiobookshelf installed first.

## Features

- 12 base themes, any accent colour, your own font and logo, light mode on Audiobookshelf 3
- Goodreads-style stars and reviews on every book, shared on the server
- Import ratings from Goodreads, StoryGraph or Hardcover
- One filter and sort panel, and search across all libraries
- Server ranking, listening stats and Year in Review
- New ebook reader with bookmarks, highlights and notes
- Settings follow each person's account, in 40 languages
- Works with Audiobookshelf 2.x and 3

## How to use

1. Install Audiobookshelf first and make your account there.
2. Open NanoHive at `http://[ZIMAOS-IP-ADDRESS]:7621` instead of Audiobookshelf and sign in with your Audiobookshelf login.
3. Open the settings, then NanoHive Theme, to pick a look.

## Before you install

NanoHive needs a running Audiobookshelf. `ABS_UPSTREAM` says where it is. The default, `http://172.17.0.1:6811`, reaches the IceStore Audiobookshelf app on the same server, so leave it if that is the one you use. For an Audiobookshelf on another port or another computer, put its address there, like `http://192.168.1.20:13378`; `localhost` does not work, because inside the app it means NanoHive itself. There is no separate login: you sign in with your Audiobookshelf account. Ratings, reviews and theme settings are kept in the app's data folder. The colours, fonts and home page choices in the Variables tab are only the first-visit defaults; everyone can change them in the theme's settings, and admins can save new server defaults there. Goodreads scores need the optional abs-tract ratings helper running somewhere, set in `NH_GOODREADS_UPSTREAM`. The app is ready a few seconds after it starts.
