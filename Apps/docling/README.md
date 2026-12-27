---
site: https://docling-project.github.io/docling/
source: https://github.com/docling-project/docling-serve
screenshots: [Converted document, Convert options]
keywords: [docling, pdf, document conversion, markdown, ocr, rag, ai, tables]
variables:
  - name: DOCLING_SERVE_API_KEY
    group: Security
    default: ""
    description: >-
      An API key that requests must send in the X-Api-Key header.
  - name: DOCLING_SERVE_MAX_NUM_PAGES
    group: Limits
    default: ""
    description: >-
      The most pages to read from one document.
  - name: DOCLING_SERVE_MAX_FILE_SIZE
    group: Limits
    default: ""
    description: >-
      The biggest file to accept, in bytes.
---

# Docling Serve

Docling Serve runs Docling, IBM's open-source document converter, as an API with a web page. It reads PDF, DOCX, PPTX, XLSX, HTML and images, understands layout, tables and reading order, and gives you Markdown, HTML or JSON.

## Features

- PDF Word PowerPoint Excel HTML and images
- Layout tables and reading order
- OCR for scanned pages
- Markdown HTML and JSON output
- API for RAG pipelines and other apps

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8118/ui.
2. Upload a document or paste a link and pick the output format.
3. Use http://[ZIMAOS-IP-ADDRESS]:8118/v1/convert/file from other apps.

## Before you install

The image is large and the first start takes a minute or two. It runs on the CPU; big documents take a while. The page and API have no login, so keep them on your home network.
