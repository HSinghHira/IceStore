---
source: https://github.com/pd3f/pd3f
keywords: [pdf, text extraction, ocr, pdf to text, pdf to markdown, documents, tesseract, Adobe Acrobat]
services:
  - { name: Web app, path: /, icon: file-code }
variables:
  - name: PD3F_WORKERS
    group: Jobs
    default: "2"
    description: >-
      How many PDFs are worked on at the same time.
  - name: PD3F_JOB_TTL
    group: Jobs
    default: "24"
    description: >-
      Hours a finished job is kept before it is deleted.
  - name: PD3F_MAX_MB
    group: Jobs
    default: "100"
    description: >-
      The largest PDF you can upload, in MB.
---

# pd3f

pd3f extracts the running text of a PDF. It joins lines back into paragraphs, rejoins words split by a hyphen, moves headers, footers and footnotes out of the way and runs OCR on scanned pages. Made for German letters and official papers, it also reads English, Spanish, French and Italian.

## Features

- Paragraphs rebuilt from lines, headings, lists and tables kept apart
- End-of-line hyphens removed where they should be
- Running headers, footers and page numbers moved or dropped
- OCR with OCRmyPDF and Tesseract for pages without text
- Plain text, Markdown, tables as CSV and the OCRed PDF

## How to use

1. Open pd3f from your dashboard.
2. Pick the language and drop in a PDF.
3. Download the text, Markdown or tables when it is done.

## Before you install

Nothing has to be set first. The web app is on `http://[ZIMAOS-IP-ADDRESS]:7516` and has no sign-in, so anyone on your network can use it; put a reverse proxy with access control in front before you open it to the internet. Jobs are kept for 24 hours. The optional flair scorer downloads its model into the data folder the first time it is used. More settings are in the Variables tab and are added in the app settings.
