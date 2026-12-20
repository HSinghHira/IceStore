---
source: https://github.com/worph/browser-mcp
keywords: [mcp, browser automation, chromium, ai, web scraping, Playwright]
services:
  - { name: Web page, path: /, icon: monitor }
  - { name: MCP endpoint, path: /mcp, icon: plug }
variables:
  - name: IDLE_TTL_MS
    group: Browser
    default: "7200000"
    description: >-
      Close Chrome after this long without use, in milliseconds.
  - name: PAGE_COLLECTOR
    group: Browser
    default: "off"
    description: >-
      Set on to close tabs nobody used for PAGE_TTL_MS.
  - name: PAGE_TTL_MS
    group: Browser
    default: "1800000"
    description: >-
      How long an unused tab stays open when PAGE_COLLECTOR is on,
      in milliseconds.
  - name: CHROME_DEVICE_SCALE_FACTOR
    group: Browser
    default: "1"
    description: >-
      Above 1 draws pages larger.
---

# Browser MCP

Browser MCP runs a real Chromium browser on your server and lets AI apps drive it over MCP: open pages, click, type, scroll, read the page and take screenshots. You can watch each tab live from your own browser, and logins stay saved between restarts.

## Features

- Headed Chromium driven with Playwright
- MCP tools to open pages, click, type, scroll and run scripts
- Watch any tab live, and take over with your mouse
- REST API for screenshots, cookies and the console
- Logins kept in the app's data folder

## How to use

1. Open Browser MCP to see the browser.
2. In your AI app, add the MCP server http://[ZIMAOS-IP-ADDRESS]:7045/mcp
3. Ask your AI to open a website.

## Before you install

Browser MCP has no password. Anyone who can reach port 7045 can drive the browser and use the sites you are signed in to. Keep it on your home network.

It needs about 1 GB of memory while Chrome is open.
