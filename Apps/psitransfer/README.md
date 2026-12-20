---
source: https://github.com/psi-4ward/psitransfer
keywords: [file sharing, file transfer, uploads, expiring links, WeTransfer]
screenshots: [New upload, Upload done with share link, Admin page]
services:
  - { name: Upload page, path: /, icon: globe }
  - { name: Admin, path: /admin, icon: server }
variables:
  - name: PSITRANSFER_UPLOAD_PASS
    group: Access
    default: ""
    description: >-
      A password people must type before they can upload. Empty lets
      anyone who can open the page upload. Downloads never need it.
  - name: PSITRANSFER_ADMIN_PASS
    group: Access
    default: ""
    description: >-
      Password for the admin page at /admin, which lists every upload
      and lets you delete them. Empty keeps the admin page off.
  - name: PSITRANSFER_REQUIRE_BUCKET_PASSWORD
    group: Access
    default: "false"
    description: >-
      true makes a password on every upload mandatory.
  - name: PSITRANSFER_DEFAULT_RETENTION
    group: Expiry
    default: "604800"
    description: >-
      How long a new upload is kept unless the uploader picks
      something else, in seconds (3600 hour, 86400 day, 604800 week).
  - name: PSITRANSFER_MAX_AGE
    group: Expiry
    default: "6480000"
    description: >-
      The longest any file is kept, in seconds, even a one-time
      download nobody fetched. 6480000 is 75 days.
  - name: PSITRANSFER_RETENTIONS
    group: Expiry
    default: ""
    description: >-
      The choices in the keep-for list, as JSON, like
      {"one-time":"one time download","3600":"1 Hour","86400":"1 Day"}.
      Empty keeps the built-in list (one time to 8 weeks).
  - name: PSITRANSFER_MAX_FILE_SIZE
    group: Limits
    default: ""
    description: >-
      The largest single file in bytes, like 2147483648 for 2 GB.
      Empty means no limit.
  - name: PSITRANSFER_MAX_BUCKET_SIZE
    group: Limits
    default: ""
    description: >-
      The largest upload (all files together) in bytes. Empty means
      no limit.
  - name: PSITRANSFER_MAX_PREVIEW_SIZE
    group: Limits
    default: "2097152"
    description: >-
      Files bigger than this many bytes get no preview. 2097152 is 2 MB.
  - name: PSITRANSFER_DEFAULT_LANGUAGE
    group: Look
    default: "en"
    description: >-
      The language when the browser's own is not available: en, de,
      fr, es, it, nl, pl, pt, ru, sv, zh and more.
  - name: PSITRANSFER_DISABLE_QR_CODE
    group: Look
    default: "false"
    description: >-
      true hides the QR code button next to the share link.
  - name: PSITRANSFER_MAIL_TEMPLATE
    group: Look
    default: ""
    description: >-
      The link behind the mail button. Empty keeps
      mailto:?subject=File Transfer&body=You can download the files here: %%URL%%. %%URL%% becomes the share link.
  - name: PSITRANSFER_BASE_URL
    group: Network
    default: "/"
    description: >-
      Serve PsiTransfer from a sub-path behind a reverse proxy, like
      /share/.
  - name: PSITRANSFER_TRUST_PROXY
    group: Network
    default: ""
    description: >-
      Set to true (or your proxy's address) behind a reverse proxy so
      the log shows the visitor's real IP address.
  - name: PSITRANSFER_FORCE_HTTPS
    group: Network
    default: ""
    description: >-
      true, or an address like https://share.example.com, sends every
      visitor to HTTPS. Only for use behind an HTTPS reverse proxy.
  - name: PSITRANSFER_FILE_UPLOADED_WEBHOOK
    group: Webhooks
    default: ""
    description: >-
      An address that gets an HTTP POST each time an upload finishes.
  - name: PSITRANSFER_FILE_DOWNLOADED_WEBHOOK
    group: Webhooks
    default: ""
    description: >-
      An address that gets an HTTP POST each time a file is downloaded.
  - name: PSITRANSFER_ACCESS_LOG
    group: Logs
    default: ":date[iso] :method :url :status :response-time :remote-addr"
    description: >-
      The access log line format (morgan). false turns the access log
      off.
---

# PsiTransfer

PsiTransfer is a simple file sharing page, like your own WeTransfer. Drop files in, choose how long they are kept, and send the link. There are no accounts and no database: everything is kept as files in one folder.

## Features

- Upload files of any size; a broken upload carries on where it stopped
- Files expire after a time you pick, or after one download
- Optional password per upload, with the files encrypted for the download link
- Download one file or all of them as a zip or tar.gz
- Previews for pictures, video, audio, text and PDF
- QR code and mail button for the share link
- Admin page that lists every upload, when you set an admin password

## How to use

1. Open PsiTransfer from the ZimaOS dashboard.
2. Drop in your files, pick how long to keep them and press **Upload**.
3. Copy the link and send it to the person who needs the files.

## Before you install

- **Anyone who can open the page can upload.** That is fine at home. To stop it, add `PSITRANSFER_UPLOAD_PASS` with a password in the app settings; downloads never need it.
- **The admin page is off** until you add `PSITRANSFER_ADMIN_PASS`. It is then at http://[ZIMAOS-IP-ADDRESS]:7117/admin.
- **Sharing outside your home** needs a reverse proxy or tunnel in front of port 7117. Set `PSITRANSFER_TRUST_PROXY` to `true` there.

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default.

PsiTransfer is at http://[ZIMAOS-IP-ADDRESS]:7117. Uploaded files are in the `data` folder and are removed by themselves when they expire.
