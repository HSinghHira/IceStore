---
site: https://github.com/sist2app/sist2
source: https://github.com/sist2app/sist2
screenshots: [Search results with previews, Index statistics]
keywords: [search, full text search, file search, ocr, documents, ebooks, index, Everything, Recoll, DocFetcher]
services:
  - { name: Admin page, path: /, icon: server }
  - { name: Search, path: /, icon: search, port: 7728 }
---

# sist2

sist2 (simple incremental search tool) scans your folders and builds a search index of everything in them: the text inside documents, PDFs, ebooks and archives, the tags of music and video, and text found in images. Then search it all from a fast web page with previews and filters.

## Features

- Reads the text inside PDF, Office files, ebooks, archives and more
- Thumbnails and previews for images, video and documents
- OCR for text in scanned documents and pictures
- Incremental scans, so a rescan only reads what changed
- Admin page to schedule scans and run search pages

## How to use

1. Open sist2 from the your dashboard. This is the admin page.
2. Add a job, set its path to /host and a folder under it, like /host/Documents, then run it.
3. Add a search frontend with that job's index and start it, then open the search page.

## Before you install

sist2 sees your whole ZimaOS `/DATA` folder at `/host` and only reads it. The index and the admin settings are kept in the app's data folder. The admin page has no sign-in, so keep it on your home network. Each search page you start uses port 4090 in the container, which is published as 7728; a second search page needs its own port.
