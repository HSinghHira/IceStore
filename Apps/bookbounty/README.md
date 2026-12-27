---
site: https://github.com/TheWicklowWolf/BookBounty
source: https://github.com/TheWicklowWolf/BookBounty
keywords: [bookbounty, readarr, ebooks, library genesis, books, downloader]
variables:
  - name: preferred_extensions_fiction
    group: Search
    default: ".epub, .mobi, .azw3, .djvu"
    description: >-
      File types to look for, in order.
  - name: search_last_name_only
    group: Search
    default: "False"
    description: >-
      Set to True to search by the author's last name only.
---

# BookBounty

BookBounty looks at your Readarr wanted list and searches Library Genesis for those books, then downloads them into a folder for Readarr to import.

## Features

- Reads Readarr's wanted list
- Searches Library Genesis
- Downloads into your books folder
- Web page to start and watch
- EPUB and other formats

## How to use

1. Set READARR_ADDRESS and READARR_API_KEY in the app settings.
2. Open http://[ZIMAOS-IP-ADDRESS]:8262.
3. Press the button to fetch the wanted list and start.

## Before you install

Set READARR_ADDRESS and READARR_API_KEY in the app settings before you use it. Books are saved in /DATA/Media/Books.
