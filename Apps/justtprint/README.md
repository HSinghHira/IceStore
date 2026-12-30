---
source: https://github.com/ngolston/JusttPrint
screenshots: [Models, Home]
keywords: [3D printing, STL, 3MF, model library, filament, OrcaSlicer, Manyfold, Thingiverse]
variables:
  - name: JUSTTPRINT_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The admin password. Made on first start when empty. It is
      set again on every start.
  - name: JUSTTPRINT_GUEST_ACCESS
    group: Sign-in
    default: ""
    description: >-
      Set to true to let people browse without signing in.
  - name: JUSTTPRINT_UPLOAD_FOLDER
    group: Library
    default: ""
    description: >-
      The folder uploads and downloads from links go to, like
      /models/upload.
  - name: JUSTTPRINT_ORGANIZE_DESTINATION
    group: Library
    default: ""
    description: >-
      Where Organize puts models, like /models.
  - name: JUSTTPRINT_FILE_TYPES
    group: Library
    default: ""
    description: >-
      Extra file types to scan, like obj,step,ply,gcode.
  - name: STL_HOME_EXCLUDE
    group: Library
    default: ""
    description: >-
      Folders to skip while scanning.
  - name: JUSTTPRINT_AUTO_BACKUP
    group: Backups
    default: ""
    description: >-
      true or false: back up the database by itself.
  - name: JUSTTPRINT_BACKUP_KEEP
    group: Backups
    default: "7"
    description: >-
      How many backups to keep.
  - name: JUSTTPRINT_AI_SERVICE
    group: AI
    default: ""
    description: >-
      openai, gemini, puter or custom, for AI tagging.
  - name: JUSTTPRINT_AI_API_KEY
    group: AI
    default: ""
    description: >-
      The API key for the AI service.
  - name: JUSTTPRINT_AI_MODEL
    group: AI
    default: ""
    description: >-
      The AI model name.
  - name: JUSTTPRINT_AI_ENDPOINT
    group: AI
    default: ""
    description: >-
      The address of a custom AI service, like a local Ollama.
  - name: JUSTTPRINT_TRUST_PROXY
    group: Network
    default: ""
    description: >-
      How many reverse proxies are in front, usually 1.
  - name: JUSTTPRINT_ALLOWED_ORIGINS
    group: Network
    default: ""
    description: >-
      Your public address behind a reverse proxy.
---

# JusttPrint

JusttPrint is a self-hosted library for your 3D printing files. It scans your folders of STL, 3MF, OBJ and STEP files, makes 3D previews, and lets you tag, rate and sort them. Keep track of your filament spools, see which models are ready to print with what you have, log prints, and open models straight in OrcaSlicer with its plugin.

## Features

- Scans STL, 3MF, OBJ and STEP folders and makes previews
- Tags, categories, ratings, notes and search
- Filament spools and a ready-to-print check
- Print status and history
- Download models from links into your library
- AI tagging with OpenAI, Gemini or a local Ollama

## How to use

1. Open the app log and find the CREDENTIALS box with the admin password.
2. Open http://[ZIMAOS-IP-ADDRESS]:8708 and sign in as admin.
3. Put your models in /DATA/3D Models with the Files app, then start a scan.

## Before you install

JusttPrint makes the admin password on its first start. It is in the CREDENTIALS box in the app log. Put your model files in /DATA/3D Models. More settings are in the Variables tab; add them in the app settings.
