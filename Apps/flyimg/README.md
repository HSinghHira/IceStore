---
site: https://flyimg.io
source: https://github.com/flyimg/flyimg
keywords: [image resizing, image processing, cdn, thumbnails, crop, compress, Cloudinary]
---

# Flyimg

Flyimg is your own image service, like Cloudinary. Put the address of any picture in a Flyimg link, add the size and quality you want, and it fetches, converts, caches and serves the result.

## Features

- Resize, crop, rotate, blur and sharpen from the link
- AVIF, WebP, MozJPEG, PNG, GIF and JPEG XL output, picked for each browser
- Face detection for smart crops
- Results cached, so the next request is instant
- A demo page to try every option

## How to use

1. Open the app to see the demo page.
2. Build a link like `http://[ZIMAOS-IP-ADDRESS]:7322/upload/w_300,q_90/` followed by the full address of a picture.
3. Use that link as the image source in your web site or app.

## Before you install

Nothing needs to be set. Open `http://[ZIMAOS-IP-ADDRESS]:7322` for the demo page; the [URL options](https://github.com/flyimg/flyimg/blob/main/docs/url-options.md) list every key you can put in a link. Anyone on your network can use the service to fetch and convert pictures from any site, so don't open the port to the internet. Flyimg reads its settings (security key, allowed domains, storage on S3) from a `parameters.yml` file, not from variables, so this app runs with upstream's defaults. Converted images are a cache inside the container and are made again after an update.
