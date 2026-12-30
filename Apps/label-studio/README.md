---
source: https://github.com/HumanSignal/label-studio
screenshots: [Create project]
keywords: [data labeling, annotation, machine learning, training data, computer vision, NLP, CVAT, Labelbox]
variables:
  - name: LABEL_STUDIO_DISABLE_SIGNUP_WITHOUT_LINK
    group: Sign-in
    default: "false"
    description: >-
      Set to true so only people with an invite link can sign up.
  - name: LABEL_STUDIO_USERNAME
    group: Sign-in
    default: ""
    description: >-
      Email of a first user made on start.
  - name: LABEL_STUDIO_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      Password of that first user.
  - name: LABEL_STUDIO_HOST
    group: Network
    default: ""
    description: >-
      The public address, if Label Studio is behind a reverse
      proxy.
  - name: LOCAL_FILES_SERVING_ENABLED
    group: Storage
    default: "false"
    description: >-
      Set to true to import files from a local folder.
---

# Label Studio

Label Studio is a data labeling tool. Make a project, import images, text, audio, video or time series, and label them in the browser with boxes, polygons, classes, transcripts and more. Then export the results in the formats machine learning tools use, like COCO, YOLO, Pascal VOC, CSV and JSON.

## Features

- Labels for images, text, audio, video, HTML and time series
- Bounding boxes, polygons, key points, classes, spans and transcripts
- Templates for common tasks, or your own label setup
- Many users and projects
- Exports to COCO, YOLO, Pascal VOC, CSV, JSON and more
- Connect a machine learning backend for pre-labels

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8682 in your browser.
2. Click Sign up and make your account.
3. Create a project, import your data and pick a labeling template.

## Before you install

Anyone who can open the page can sign up. Set LABEL_STUDIO_DISABLE_SIGNUP_WITHOUT_LINK to true after you make your account. More settings are in the Variables tab; add them in the app settings.
