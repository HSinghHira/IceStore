---
site: https://github.com/meme-search/meme-search
source: https://github.com/meme-search/meme-search
screenshots: [Search, Memes with descriptions and tags, Add a folder of memes]
keywords: [memes, image search, AI, vector search, OCR, image to text, photo library]
variables:
  - name: OPENAI_API_BASE_URL
    group: OpenAI-compatible API
    default: ""
    description: >-
      Base address of an OpenAI-compatible API, for example
      https://api.openai.com/v1.
  - name: OPENAI_API_KEY
    group: OpenAI-compatible API
    default: ""
    description: >-
      API key for that API.
  - name: OPENAI_VISION_MODEL
    group: OpenAI-compatible API
    default: ""
    description: >-
      Vision model to use, for example gpt-4o-mini.
---

# Meme Search

Meme Search indexes your meme collection and lets you search it by the text and description of each image. A local image-to-text model writes a description of every meme, and vector search finds the right one even when you only remember the gist. Upload memes by drag and drop, tag them, edit descriptions and browse by folder. Everything runs on your own server; an OpenAI-compatible vision API can be used instead of the local model.

## Features

- Search memes by text and meaning (vector search)
- Local image-to-text descriptions, or an OpenAI-compatible API
- Drag-and-drop and paste uploads
- Tags, folders and filters
- Edit descriptions and re-scan folders
- Dark mode

## How to use

1. Set MEME_SEARCH_ALLOWED_HOSTS to your ZimaOS IP address, then open Meme Search.
2. Upload memes, or copy folders of memes into the memes folder and add them under Settings, then Directory paths.
3. Press Generate to describe your memes, then search for them.

## Before you install

Set MEME_SEARCH_ALLOWED_HOSTS to your ZimaOS IP address before you open the page. Replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP address. The local image-to-text service downloads its AI model on first use and needs several GB of memory. With little memory, set IMAGE_DESCRIPTION_PROVIDER to openai and add an API key. Meme Search has no sign-in. Anyone who can reach the port can use it.
