---
site: https://pypi.org/project/pypiserver/
source: https://github.com/pypiserver/pypiserver
keywords: [pypiserver, pypi, python, pip, package index, private packages]
---

# pypiserver

pypiserver is a small PyPI-compatible package index. Drop Python wheels and source packages into its folder and pip can install them from your home server, for private packages or an offline cache.

## Features

- Works with pip, uv and Poetry
- Serves wheels and source packages from a folder
- Simple index page in the browser
- Falls back to PyPI for missing packages if you like

## How to use

1. Copy packages into /DATA/AppData/pypiserver/packages.
2. Open http://[ZIMAOS-IP-ADDRESS]:8180 to see the index.
3. Install with pip install --index-url http://[ZIMAOS-IP-ADDRESS]:8180/simple/ yourpackage.

## Before you install

Start the installation. It is ready in a second. Put your package files in /DATA/AppData/pypiserver/packages. Uploads with twine are turned off until you add a password file (see the docs).
