---
source: https://github.com/johnwarne/upvote-rss
keywords: [rss, reddit, hacker news, lemmy, feeds, news]
screenshots: [Build and preview a feed]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: REDDIT_USER
    group: Reddit
    default: ""
    description: >-
      Your Reddit user name.
  - name: REDDIT_CLIENT_ID
    group: Reddit
    default: ""
    description: >-
      Client ID of your Reddit web app.
  - name: REDDIT_CLIENT_SECRET
    group: Reddit
    default: ""
    description: >-
      Client secret of your Reddit web app.
  - name: OLLAMA_URL
    group: AI summaries
    default: ""
    description: >-
      Your Ollama address, like http://[ZIMAOS-IP-ADDRESS]:11434.
  - name: OLLAMA_MODEL
    group: AI summaries
    default: ""
    description: >-
      The Ollama model to use.
  - name: OPENAI_API_KEY
    group: AI summaries
    default: ""
    description: >-
      Your OpenAI API key.
  - name: OPENAI_API_MODEL
    group: AI summaries
    default: "gpt-4o-mini"
    description: >-
      The OpenAI model.
  - name: GOOGLE_GEMINI_API_KEY
    group: AI summaries
    default: ""
    description: >-
      Your Gemini API key.
  - name: ANTHROPIC_API_KEY
    group: AI summaries
    default: ""
    description: >-
      Your Anthropic API key.
  - name: ANTHROPIC_API_MODEL
    group: AI summaries
    default: ""
    description: >-
      The Anthropic (Claude) model.
  - name: MISTRAL_API_KEY
    group: AI summaries
    default: ""
    description: >-
      Your Mistral API key.
  - name: DEEPSEEK_API_KEY
    group: AI summaries
    default: ""
    description: >-
      Your DeepSeek API key.
  - name: OPENAI_COMPATIBLE_URL
    group: AI summaries
    default: ""
    description: >-
      Full chat completions address of an OpenAI-compatible
      service, like OpenRouter.
  - name: OPENAI_COMPATIBLE_API_KEY
    group: AI summaries
    default: ""
    description: >-
      Its API key.
  - name: OPENAI_COMPATIBLE_API_MODEL
    group: AI summaries
    default: ""
    description: >-
      Its model.
  - name: SUMMARY_SYSTEM_PROMPT
    group: AI summaries
    default: ""
    description: >-
      Your own instructions for summaries. Empty keeps the
      built-in prompt.
  - name: SUMMARY_TEMPERATURE
    group: AI summaries
    default: "0.4"
    description: >-
      Higher is more creative.
  - name: SUMMARY_MAX_TOKENS
    group: AI summaries
    default: "1000"
    description: >-
      The longest summary in tokens.
  - name: REDIS_HOST
    group: Caching
    default: ""
    description: >-
      A Redis server to cache in instead of the cache folder.
  - name: REDIS_PORT
    group: Caching
    default: "6379"
    description: >-
      The Redis port.
  - name: CLEAR_WEBPAGES_WITH_CACHE
    group: Caching
    default: "true"
    description: >-
      false keeps saved pages and summaries when you refresh the
      cache.
  - name: READABILITY_JS_URL
    group: Parsers
    default: ""
    description: >-
      A Readability JS server for better article text.
  - name: MERCURY_URL
    group: Parsers
    default: ""
    description: >-
      A Mercury Parser server for better article text.
  - name: BROWSERLESS_URL
    group: Parsers
    default: ""
    description: >-
      A Browserless server for pages that need JavaScript.
  - name: BROWSERLESS_TOKEN
    group: Parsers
    default: ""
    description: >-
      The Browserless token.
  - name: MAX_EXECUTION_TIME
    group: Limits
    default: "60"
    description: >-
      Seconds a feed may take to build. Raise it for AI summaries.
---

# Upvote RSS

Upvote RSS makes RSS feeds of the most popular posts from Reddit, Hacker News, Lemmy, Lobste.rs, PieFed, Mbin and GitHub, so your feed reader only shows what the community voted up. Feeds can include the article, top comments and an AI summary.

## Features

- Feeds for Reddit, Hacker News, Lemmy, Lobste.rs, PieFed, Mbin and GitHub
- Filter by score, by a share of the average, or by posts per day
- Article content, top comments and the score in each item
- Optional AI summaries with Ollama, OpenAI, Gemini, Anthropic and others
- Hide or blur NSFW posts, skip old posts
- Preview the feed before you copy its address

## How to use

1. Open Upvote RSS from the ZimaOS dashboard.
2. Pick a platform and community and the filter you like.
3. Press Copy RSS URL and add it to your feed reader.

## Before you install

- **Reddit needs API access**: make a web app at reddit.com/prefs/apps and add `REDDIT_USER`, `REDDIT_CLIENT_ID` and `REDDIT_CLIENT_SECRET` in the app settings. The other platforms work without anything.
- **AI summaries** need one of the AI settings, like `OLLAMA_URL` and `OLLAMA_MODEL` for a local Ollama.
- There is no login; anyone who can open the page can make feeds.

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default.

Upvote RSS is at http://[ZIMAOS-IP-ADDRESS]:7139.
