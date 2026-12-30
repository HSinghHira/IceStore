---
site: https://github.com/ossilampe/Docker/tree/main/STL-Copilot
source: https://github.com/ossilampe/Docker
screenshots: [Projects with 3D previews, 3D view of an STL model, G-code layer by layer, Project folder with description]
keywords: [3D printing, STL, 3MF, G-code, model library, slicer, Bambu Studio, OrcaSlicer, MakerWorld, Manyfold]
variables:
  - name: ADMIN_USER
    group: First account
    default: ""
    description: >-
      Makes the first administrator with this name at start, instead
      of on the web page. Needs ADMIN_PASSWORD too. Only used while
      there are no users yet.
  - name: ADMIN_PASSWORD
    group: First account
    default: ""
    description: >-
      Password for ADMIN_USER.
  - name: TRUSTED_PROXY
    group: Network
    default: "127.0.0.1"
    description: >-
      Address of your reverse proxy, when you open STL-Copilot through
      one with https.
  - name: PREVIEW_JOBS
    group: Previews
    default: "2"
    description: >-
      How many previews are made at once. Set 1 on weak devices.
  - name: PREVIEW_MEMORY_MB
    group: Previews
    default: ""
    description: >-
      Memory for each preview in MB. Blank means half of the memory,
      at least 1024 and at most 4096.
  - name: UPDATE_CHECK
    group: Updates
    default: "1"
    description: >-
      Set 0 to stop the daily check for a newer version.
---

# STL-Copilot

STL-Copilot shows the folders on your server as 3D printing projects. Each folder gets spinning 3D previews, its description, print time, weight and filament colours, and you can search, download or open a file straight in your slicer. Your files stay where they are.

## Features

- 3D previews for STL, 3MF, OBJ, STEP and GLB, and G-code layer by layer
- Print time, weight and filaments read from 3MF and G-code
- Edit md descriptions in the browser, with author, license and source
- Open in Bambu Studio, OrcaSlicer, Anycubic Slicer Next or Creality Print
- Tags, a printed mark, favourites and duplicate file finder
- MakerWorld matching, users with roles, API tokens, English and German

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8443 in your browser.
2. Create your account. The first account becomes the administrator.
3. Check your print folder under Settings, Libraries.
4. Switch the language to English under Settings if it opens in German.

## Before you install

Change the host path of the print folder (`/bibliotheken/3D-Prints`) to the folder that already holds your 3D print files. Open the page right after installing and make your account: whoever opens it first becomes the administrator. More settings are in the Variables tab; add them in the app settings.

If no administrator can sign in any more, run `docker exec -it stl-copilot verwaltung passwort NAME` on the server. It prints a one-time password.
