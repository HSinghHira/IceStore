---
name: GPT to PDF
site: https://www.gpttopdf.site
source: https://github.com/PrafulCodes/GPT-to-PDF
screenshots: [Home, Making a PDF]
keywords: [ChatGPT, PDF export, chat export, conversation archive, converter, OpenAI]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: RATE_LIMIT_GENERATE_DAILY_BUDGET
    group: Limits
    default: "1000"
    description: >-
      How many PDFs the whole app makes per day (UTC), for everyone together.
      Each visitor can also make at most 10 PDFs in 10 minutes and 50 a day.
  - name: RATE_LIMIT_STATS_DAILY_BUDGET
    group: Limits
    default: "20000"
    description: >-
      How many times per day the page may ask for the PDF counter shown at the
      bottom.
  - name: RATE_LIMIT_TELEMETRY_DAILY_BUDGET
    group: Limits
    default: "5000"
    description: >-
      How many usage reports per day the page may save in the app's own
      database. They never leave your box.
  - name: RATE_LIMIT_SECRET
    group: Security
    default: ""
    description: >-
      The key used to store visitors' addresses as anonymous codes for the
      limits. It is made on first start and kept in state/secrets.env. Only
      set it if you want your own (at least 32 characters).
  - name: GPTPDF_NO_SANDBOX
    group: Chromium
    default: ""
    description: >-
      Leave blank: on start the app checks whether Chromium's sandbox can run
      and turns it off when Docker blocks it. Set to 1 to always turn it off.
---

# GPT to PDF

Paste a public ChatGPT share link and get a neatly formatted PDF of the whole conversation. The page is fetched and turned into a PDF on your own box, with no account and no browser extension. Originally developed by [Praful Mohite](https://github.com/PrafulCodes); this is the open-source app behind [gpttopdf.site](https://www.gpttopdf.site), under the Praful Attribution License.

## Features

- Converts public ChatGPT share links (`chatgpt.com/share/...`) into PDFs
- Clean typography that works on phones and computers
- Markdown, tables, code blocks with syntax highlighting and math (KaTeX)
- Rendered by headless Chromium inside the app
- No login and no browser extension
- Built-in limits per visitor (10 PDFs in 10 minutes, 50 a day), so one device can't hog it

## How to use

1. In ChatGPT, open a conversation, click **Share** and copy the link.
2. Open the app from your dashboard, or go to `http://[ZIMAOS-IP-ADDRESS]:7332`.
3. Paste the link and click Generate PDF.
4. Wait a few seconds and save the PDF.

## Before you install

Nothing needs setting: the database passwords and the rate-limit key are made on first start and kept in `state/secrets.env` in the app's `data` folder, and the first start takes a minute or two. Your box must be able to reach `chatgpt.com`, because the app reads the shared conversation from there; only public share links work, never private chats. There is no sign-in, so anyone who can open the app can use it: keep it on your home network. Compared with the hosted site, this build does not redirect to gpttopdf.site, works over plain http, leaves out the site's AdSense and Microsoft Clarity scripts, and starts its PDF counter at 0. Five more settings are in the Variables tab and are added in the app settings.
