---
source: https://github.com/jupyter/docker-stacks
keywords: [notebooks, python, data science, jupyter, ide, Google Colab]
screenshots: [Notebook and files side by side]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: JUPYTER_TOKEN
    group: Sign-in
    default: ""
    description: >-
      A token (password) of your own. Not set means a new random one
      on every start, shown in the logs. Never set it to an empty
      value: that turns sign-in off.
  - name: GRANT_SUDO
    group: Advanced
    default: "no"
    description: >-
      Set yes to let the notebook user use sudo, to install system
      packages.
  - name: NB_UID
    group: Advanced
    default: "1000"
    description: >-
      The user ID that owns your files.
  - name: NB_GID
    group: Advanced
    default: "100"
    description: >-
      The group ID that owns your files.
  - name: JUPYTER_ENABLE_LAB
    group: Advanced
    default: "yes"
    description: >-
      Kept for older setups; JupyterLab is always the default.
---

# JupyterLab

JupyterLab is the web workspace for Jupyter notebooks. Write Python in notebooks, open terminals, edit files and look at data, all in your browser. This is the official minimal Jupyter image; install more Python packages from a notebook or the terminal with pip or mamba.

## Features

- Jupyter notebooks with Python 3
- Terminal, text editor and file browser in tabs
- Install any package with pip or mamba
- Markdown, charts and rich output in notebooks
- Your work saved in the app's data folder

## How to use

1. Open the app's logs and copy the token from the address shown there.
2. Open JupyterLab and paste the token.
3. Save notebooks in the work folder so they are kept.

## Before you install

JupyterLab asks for a token. Set JUPYTER_TOKEN in the app settings to choose your own; otherwise a new one is printed in the app's logs on every start.

Only files in the work folder (/DATA/AppData/jupyterlab/work) are kept. Packages you install with pip are lost when the app is updated, so keep a requirements.txt in work.
