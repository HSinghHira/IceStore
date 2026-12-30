---
site: https://filex.sh
source: https://github.com/BRF-Tech/filex
screenshots: [Home, Search, Photos]
keywords: [file manager, file browser, S3, SFTP, WebDAV, SMB, share links, Nextcloud]
variables:
  - name: FILEX_SECRET_KEY
    group: Security
    default: ""
    description: >-
      A long secret of your own that seals S3 keys and Web Push.
      Back it up with the data.
  - name: FILEX_ADMIN_EMAIL
    group: Setup
    default: ""
    description: >-
      The first admin email. Empty makes admin@local.
  - name: FILEX_ADMIN_PASSWORD
    group: Setup
    default: ""
    description: >-
      The first admin password. Empty makes a random one shown
      once in the log.
  - name: FILEX_PUBLIC_URL
    group: Address
    default: ""
    description: >-
      The address people use to reach filex
---

# filex

filex is a file manager for your own server. It shows your ZimaOS folders in a clean web page, and can add S3 buckets, SFTP, WebDAV, FTP and SMB shares next to them. Share files with links, find them with full text search, and get deleted files back from the trash or an older version.

## Features

- Your folders, S3, SFTP, WebDAV, FTP and SMB in one place
- Share links and file requests
- Full text search and tags
- Trash and file versions
- Accounts with their own drive page
- Office editor and more as apps from the admin panel

## How to use

1. Open the filex log in the ZimaOS app settings and copy the admin email and password it shows once.
2. Open http://[ZIMAOS-IP-ADDRESS]:8666/admin in your browser and sign in.
3. Change the password, then give people accounts. They use http://[ZIMAOS-IP-ADDRESS]:8666/drive

## Before you install

The first password is printed only once in the log. Copy it right after the install. filex shows your whole /DATA folder. Give other accounts only the folders they need. To save S3 keys and use Web Push, set FILEX_SECRET_KEY to a long secret of your own in the app settings. More settings are in the Variables tab; add them in the app settings.
