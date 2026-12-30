---
source: https://github.com/tracefinity/tracefinity
screenshots: [Tool library, Tool editor, Bin editor]
keywords: [Gridfinity, 3D printing, STL, tool organizer, bins, 3MF, CAD, workshop]
variables:
  - name: GOOGLE_API_KEY
    group: AI tracing
    default: ""
    description: >-
      A Google Gemini API key for better tracing.
  - name: FAL_KEY
    group: AI tracing
    default: ""
    description: >-
      A fal.ai API key for tracing.
  - name: REPLICATE_API_TOKEN
    group: AI tracing
    default: ""
    description: >-
      A Replicate API token for tracing.
  - name: AUTO_NAMING
    group: AI tracing
    default: ""
    description: >-
      Turn on automatic names for traced tools.
  - name: STL_RETENTION_HOURS
    group: Files
    default: "24"
    description: >-
      Hours exported STL, 3MF and zip files are kept.
---

# Tracefinity

Tracefinity makes custom Gridfinity bins from photos of your tools. Lay your tools on a sheet of paper, take a photo from above, and Tracefinity traces their outlines, saves them to your library and lays them out in a bin. Then download an STL or 3MF file and print it. Tracing works with a local model, or with Google Gemini, fal.ai or Replicate for better results.

## Features

- Traces tool outlines from a photo on A4, Letter, A3 or Tabloid paper
- Library of traced tools, grouped into projects
- Bin editor to arrange tools in Gridfinity bins
- STL and 3MF downloads for 3D printing
- Local tracing model, or Gemini, fal.ai or Replicate

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8677 in your browser.
2. Upload a photo of your tools on paper and adjust the paper corners.
3. Save the traced tools, make a bin and download the STL.

## Before you install

More settings are in the Variables tab; add them in the app settings.
