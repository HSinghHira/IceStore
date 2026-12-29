---
site: https://plantuml.com/
source: https://github.com/plantuml/plantuml-server
screenshots: [Editor]
keywords: [plantuml, uml, diagrams, sequence diagram, class diagram, text to diagram]
variables:
  - name: PLANTUML_LIMIT_SIZE
    group: Server
    default: "4096"
    description: >-
      The biggest picture size in pixels.
  - name: BASE_URL
    group: Server
    default: ""
    description: >-
      A path to serve under, like plantuml, for a reverse proxy.
---

# PlantUML Server

PlantUML Server turns PlantUML text into diagrams. Type a sequence, class, activity or other diagram on its page and see the picture, or point wikis and editors at it to draw diagrams for them.

## Features

- Sequence class activity and state diagrams
- Gantt mind maps and wireframes
- PNG SVG and text output
- Links that other apps can show as images
- No account needed

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:7965.
2. Type PlantUML text in the editor and see the diagram.
3. Use http://[ZIMAOS-IP-ADDRESS]:7965 as the PlantUML server in apps like Gitea, BookStack or VS Code.

## Before you install

Start the installation. It is ready in about ten seconds. Nothing is stored, so there is no folder to back up.
