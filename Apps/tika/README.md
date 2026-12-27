---
site: https://tika.apache.org/
source: https://github.com/apache/tika
keywords: [apache tika, text extraction, ocr, metadata, pdf, paperless]
---

# Apache Tika Server

Apache Tika finds and pulls out the text and metadata of more than a thousand file types, from PDFs and Office files to pictures and audio. Tika Server offers this as a REST API that apps such as Paperless-ngx, Nextcloud and search engines call.

## Features

- Text and metadata from 1,000+ formats
- REST API
- Detects file types
- Language detection
- Used by Paperless-ngx and others

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8321 for the list of endpoints.
2. Point your app's Tika address at http://[ZIMAOS-IP-ADDRESS]:8321.
3. Try it with curl -T file.pdf http://[ZIMAOS-IP-ADDRESS]:8321/tika.

## Before you install

There is no app page, only an API. Open http://[ZIMAOS-IP-ADDRESS]:8321 to see its endpoints. Add http://[ZIMAOS-IP-ADDRESS]:8321 as the Tika address in apps such as Paperless-ngx.
