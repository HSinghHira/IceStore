---
source: https://github.com/cooklang/cookcli
keywords: [recipes, cooklang, shopping list, pantry, meal planning, cooking]
screenshots: [Recipe book, Recipe with ingredients and steps, Shopping list]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: COOK_ADMIN_USER
    group: Sign-in
    default: "admin"
    description: >-
      Name of the user made on first start. Used only on the
      very first start.
  - name: COOK_ADMIN_PASSWORD
    group: Sign-in
    default: "(made for you)"
    description: >-
      Password for that user. Blank means one is made and
      printed in the log. Used only on the very first start.
---

# CookCLI

CookCLI is the official web server and command-line tool for Cooklang, a simple text format for recipes. Keep your recipes as plain .cook files in a folder; CookCLI shows them as a searchable recipe book in your browser, scales servings, builds a shopping list from several recipes, tracks what is in your pantry and plans menus.

## Features

- Recipe book from plain .cook text files
- Search, tags and folders
- Scale any recipe to more or fewer servings
- Shopping list from many recipes at once
- Pantry and menu planning
- Edit recipes in the browser

## How to use

1. Open the app in your browser.
2. Sign in with the user and password from the app log to add or edit recipes.
3. Or copy .cook files into /DATA/AppData/cookcli/recipes with the Files app.

## Before you install

Anyone who can open the page can read your recipes. Changing them needs the sign-in from the app log.
