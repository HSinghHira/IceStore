---
site: https://atsumeru.xyz
source: https://github.com/Atsumeru-xyz/Atsumeru
keywords: [manga, comics, light novels, ebook reader, cbz, comic server, Komga, Kavita]
services:
  - { name: Web Reader, path: /, icon: globe }
  - { name: API docs, path: /swagger-ui/index.html, icon: code }
---

# Atsumeru

Atsumeru is a media server for manga, comics and light novels. It imports your files, reads their metadata and lets you read them in the browser or in its apps for Windows, Linux, Mac and Android, with your history synced.

## Features

- Reads CBZ, CBR, ZIP, RAR, 7z, PDF, EPUB, FB2 and DjVu books
- Imports metadata from ComicInfo.xml and book_info.json, or from online catalogs
- Automatic, custom and metadata-based categories
- Several users, each with their own history and access rules
- Web reader plus native apps for desktop and Android
- REST API with Swagger docs at /swagger-ui/index.html

## How to use

1. Open the app's logs in ZimaOS and find the line "[Admin] user created with password". The user name is Admin.
2. Open Atsumeru from the your dashboard and sign in as Admin with that password.
3. Add /library as an import folder in the settings and start an import.

## Before you install

Atsumeru makes an admin account named Admin on its first start and writes the password once in the app's logs, on the line "[Admin] user created with password". Copy it before you restart the app, and change it after you sign in. Your books are read from `/DATA/Media/Books`, mounted inside the app as `/library`; change that folder in the app settings if your books are elsewhere, then add `/library` as an import folder in Atsumeru. The image is for amd64 (x86) machines only. The first start takes about a minute.
