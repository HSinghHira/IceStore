---
source: https://github.com/24eme/signaturepdf
keywords: [pdf, e-signature, sign pdf, merge pdf, compress pdf, documents, DocuSign, Adobe Sign]
variables:
  - name: UPLOAD_MAX_FILESIZE
    group: Server
    default: "24M"
    description: >-
      The largest PDF you can upload, like 48M. Set POST_MAX_SIZE to the
      same value.
  - name: POST_MAX_SIZE
    group: Server
    default: "24M"
    description: >-
      The largest upload request, like 48M. Keep it the same as
      UPLOAD_MAX_FILESIZE.
  - name: MAX_FILE_UPLOADS
    group: Server
    default: "201"
    description: >-
      Most pages in a PDF, plus one, like 401 for 400 pages.
  - name: SERVERNAME
    group: Server
    default: "localhost"
    description: >-
      The address people use, like pdf.example.com, for links in shared
      signing.
  - name: DISABLE_ORGANIZATION
    group: Features
    default: "false"
    description: >-
      Set to true to hide the Organize pages tool.
  - name: PDF_DEMO_LINK
    group: Features
    default: "true"
    description: >-
      Set to false to hide the demo PDF link, or give your own link.
  - name: PDF_STORAGE_ENCRYPTION
    group: Features
    default: "false"
    description: >-
      Set to true to offer encryption of shared PDFs.
---

# Signature PDF

Signature PDF lets you sign PDF documents and work with them in the browser, without sending them to an outside service. Add a signature, initials, text or a stamp, sign with several people through a shared link, merge and reorder pages, edit metadata and make files smaller.

## Features

- Sign with a drawn, typed or uploaded signature, initials, text or checkmarks
- Shared signing with several people through one link
- Organize pages, merge PDFs, rotate and delete pages
- Edit a PDF's metadata
- Compress PDFs to make them smaller
- Files you sign alone stay in your browser and are not kept

## How to use

1. Open Signature PDF from the your dashboard.
2. Pick Sign, Organize, Metadata or Compress and choose a PDF.
3. Add your signature, then download the signed PDF, or share it for others to sign.

## Before you install

There is no login: anyone on your network can sign and edit PDFs with it. Files you sign alone are handled and then dropped; only PDFs you share for signing by several people are kept, in `/DATA/AppData/signaturepdf/data`. The pages are in English here; set `DEFAULT_LANGUAGE` to `fr_FR.UTF-8` for French. The image is for amd64 (x86) machines only. The app starts in a few seconds.
