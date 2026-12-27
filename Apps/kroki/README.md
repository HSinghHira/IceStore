---
site: https://kroki.io/
source: https://github.com/yuzutech/kroki
keywords: [kroki, diagrams, graphviz, plantuml, d2, text to diagram, api]
variables:
  - name: KROKI_SAFE_MODE
    group: Server
    default: "secure"
    description: >-
      unsafe, safe or secure. Secure stops diagrams from reading
      files or other addresses.
  - name: KROKI_MAX_URI_LENGTH
    group: Server
    default: "4096"
    description: >-
      The longest GET link it accepts.
---

# Kroki

Kroki is one HTTP API for drawing diagrams from text. It speaks GraphViz, PlantUML, C4, D2, DBML, Ditaa, Erd, Nomnoml, Pikchr, Structurizr, Svgbob, Vega, WaveDrom and more, so wikis and editors can show them as pictures.

## Features

- More than twenty diagram languages in one API
- SVG PNG and PDF output
- Simple GET links for wikis and docs
- Works with AsciiDoctor GitLab and editors
- No data stored

## How to use

1. Send diagram text to http://[ZIMAOS-IP-ADDRESS]:7966, for example http://[ZIMAOS-IP-ADDRESS]:7966/graphviz/svg.
2. Use http://[ZIMAOS-IP-ADDRESS]:7966 as the Kroki server in your wiki or editor.

## Before you install

Start the installation. It is ready in about ten seconds. Mermaid, BPMN, Excalidraw and diagrams.net need extra Kroki containers that this app does not include.
