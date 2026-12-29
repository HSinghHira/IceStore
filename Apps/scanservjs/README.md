---
source: https://github.com/sbs20/scanservjs
screenshots: [Scan]
keywords: [scanner, scan to pdf, ocr, sane, airscan, document scanning, paperless]
variables:
  - name: AIRSCAN_DEVICES
    group: Scanners
    default: ""
    description: >-
      AirScan scanners to add, separated by semicolons, like
      "Office" = "http://192.168.1.50/eSCL".
  - name: PIXMA_HOSTS
    group: Scanners
    default: ""
    description: >-
      Canon PIXMA scanner addresses
  - name: SANED_NET_HOSTS
    group: Scanners
    default: ""
    description: >-
      Addresses of saned scan servers
  - name: DEVICES
    group: Scanners
    default: ""
    description: >-
      Scanner names to always add
  - name: SCANIMAGE_LIST_IGNORE
    group: Scanners
    default: ""
    description: >-
      Set to true to skip looking for scanners with scanimage -L
  - name: DELIMITER
    group: Scanners
    default: ";"
    description: >-
      The separator for the lists above
---

# scanservjs

scanservjs puts a web page in front of your scanner. Plug a USB scanner into your ZimaOS box, or use one on your network, and scan from a phone, tablet or computer. Pick the area, resolution and mode, preview, then save as PDF, JPG, PNG or text with OCR.

## Features

- Works with any SANE scanner, by USB or over the network (AirScan, PIXMA, saned)
- Preview and crop before you scan
- Save as PDF, JPG, PNG, TIF or text with OCR
- Batch mode with the document feeder or by flipping pages
- Filters, many languages and a REST API

## How to use

1. Plug your scanner into the ZimaOS box, or turn on a network scanner.
2. Open http://[ZIMAOS-IP-ADDRESS]:8565 in your browser.
3. Pick your scanner, then click Preview.
4. Drag the box around the part you want and click Scan.
5. Open Files to download your scans.

## Before you install

scanservjs runs with full access to your box's devices, so it can reach USB scanners. It has no login, so anyone on your network can scan and download scans. A network scanner it can't find by itself goes in AIRSCAN_DEVICES, PIXMA_HOSTS or SANED_NET_HOSTS. More settings are in the Variables tab; add them in the app settings.
