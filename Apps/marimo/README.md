---
site: https://marimo.io/
source: https://github.com/marimo-team/marimo
screenshots: [A notebook with a chart, Data table, SQL cell]
keywords: [marimo, python, notebook, jupyter, data science, reactive, sql]
variables:
  - name: MARIMO_PASSWORD
    group: Login
    default: ""
    description: >-
      The password. Leave it out to use the one made on first
      start.
---

# marimo

marimo is a reactive notebook for Python. Change a cell and everything that depends on it runs again. Notebooks are plain .py files you can keep in Git, run as scripts or share as web apps, with SQL, charts and UI elements built in.

## Features

- Reactive cells that stay in sync
- Notebooks saved as plain Python files
- SQL cells and interactive charts
- Buttons sliders and tables as UI elements
- Run notebooks as web apps

## How to use

1. Open the app's logs in ZimaOS and copy the password from the CREDENTIALS box.
2. Open http://[ZIMAOS-IP-ADDRESS]:8111 and type the password.
3. Make a new notebook; it is saved in /DATA/AppData/marimo/notebooks.

## Before you install

The password is in the CREDENTIALS box in the app's logs. Notebooks can run any Python code, so only share the password with people you trust.
