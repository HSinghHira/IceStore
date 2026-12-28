---
site: https://feeds.fun
source: https://github.com/Tiendil/feeds.fun
screenshots: [News sorted by score with tags]
keywords: [RSS reader, news reader, AI tags, Atom, feeds, OpenAI, Gemini, Feedly]
variables:
  - name: FFUN_USER_SETTINGS_SECRET_KEY
    group: Security
    default: ""
    description: >-
      Key that encrypts the API keys saved in the settings. Blank uses the one
      made on the first start.
  - name: FFUN_LIBRARIAN_TAG_PROCESSORS_CONFIG
    group: AI tags
    default: "/ffun/tag_processors.toml"
    description: >-
      Path to the tag processors config (models and prompts used for AI tags).
---

# Feeds Fun

Feeds Fun is an RSS and Atom news reader that adds tags to every news item, with simple rules and with the AI model of your choice (OpenAI or Gemini). You make rules like "elon-musk + space = +5" or "politics = -10", and Feeds Fun sorts and hides news by the score. Read only what matters to you, filter out the rest, and add feeds from OPML or ready-made collections.

## Features

- RSS and Atom feeds, OPML import
- AI tags with OpenAI or Gemini, plus rule-based tags
- Scoring rules to sort and hide news
- Filter by tags and score
- Ready-made feed collections
- Single-user mode, no sign-in

## How to use

1. Open Feeds Fun and add your feeds, or import an OPML file.
2. Under Settings, add an OpenAI or Gemini API key to get AI tags.
3. Make rules from tags to score news, then read news sorted by score.

## Before you install

Feeds Fun runs in single-user mode with no sign-in. Anyone who can reach the port can read and change your feeds. AI tags need your own OpenAI or Gemini API key, added under Settings in the app.
