---
site: https://jina.ai/reader/
source: https://github.com/jina-ai/reader
keywords: [web scraper, markdown, llm, crawler, reader, url to text, AI, r.jina.ai]
variables:
  - name: GCP_STORAGE_ENDPOINT
    group: Cache
    default: ""
    description: >-
      Address of an S3-compatible server used to cache fetched pages (leave empty
      for no cache)
  - name: GCP_STORAGE_BUCKET
    group: Cache
    default: ""
    description: >-
      Bucket name for the cache
  - name: GCP_STORAGE_ACCESS_KEY
    group: Cache
    default: ""
    description: >-
      Access key for the cache bucket
  - name: GCP_STORAGE_SECRET_KEY
    group: Cache
    default: ""
    description: >-
      Secret key for the cache bucket
---

# Jina Reader

Jina Reader takes a web address and gives back the page as clean Markdown that an AI model can read: no menus, no ads, no scripts. It opens each page in its own headless Chrome, so pages built with JavaScript work too, and it can also read PDFs and office files. This is the open-source build of the Reader service, running on your own server with no API key.

## Features

- Put any address after the app's address to get its text
- Renders JavaScript pages in headless Chrome
- Markdown, HTML, text or screenshot output
- Reads PDFs and office documents
- Search-free, key-free and stateless by default
- Optional cache in an S3-compatible bucket

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8388/https://example.com in a browser to see the page as Markdown.
2. Use the same address from your AI tools or scripts in place of r.jina.ai.
3. Add headers like X-Return-Format to choose another output.

## Before you install

Reader has no home page. Open http://[ZIMAOS-IP-ADDRESS]:8388/ followed by a full web address, and replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP address. Each request opens the page in Chrome, so it needs about 1 GB of free memory.
