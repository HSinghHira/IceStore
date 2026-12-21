---
site: https://grocy.info
source: https://github.com/grocy/grocy
keywords: [groceries, pantry, inventory, shopping list, meal planning, chores, household]
screenshots: [Stock overview, Meal plan, Chores, Shopping list]
variables:
  - name: GROCY_CURRENCY
    group: Region
    default: "USD"
    description: >-
      Your currency code, like EUR, GBP or INR.
  - name: GROCY_DEFAULT_LOCALE
    group: Region
    default: "en"
    description: >-
      The language for new users, like de, fr or en_GB.
  - name: GROCY_CALENDAR_FIRST_DAY_OF_WEEK
    group: Region
    default: ""
    description: >-
      The first day of the week: 0 for Sunday, 1 for Monday. Empty follows the language.
  - name: GROCY_MEAL_PLAN_FIRST_DAY_OF_WEEK
    group: Region
    default: ""
    description: >-
      The first day of the meal plan week: 0 for Sunday, 1 for Monday.
  - name: GROCY_FEATURE_FLAG_SHOPPINGLIST
    group: Features
    default: "true"
    description: >-
      Set to false to hide shopping lists.
  - name: GROCY_FEATURE_FLAG_RECIPES
    group: Features
    default: "true"
    description: >-
      Set to false to hide recipes and the meal plan.
  - name: GROCY_FEATURE_FLAG_CHORES
    group: Features
    default: "true"
    description: >-
      Set to false to hide chores.
  - name: GROCY_FEATURE_FLAG_TASKS
    group: Features
    default: "true"
    description: >-
      Set to false to hide tasks.
  - name: GROCY_FEATURE_FLAG_BATTERIES
    group: Features
    default: "true"
    description: >-
      Set to false to hide batteries.
  - name: GROCY_FEATURE_FLAG_EQUIPMENT
    group: Features
    default: "true"
    description: >-
      Set to false to hide equipment.
  - name: GROCY_FEATURE_FLAG_CALENDAR
    group: Features
    default: "true"
    description: >-
      Set to false to hide the calendar.
  - name: GROCY_FEATURE_FLAG_STOCK_PRICE_TRACKING
    group: Features
    default: "true"
    description: >-
      Set to false to stop tracking prices.
  - name: GROCY_AUTH_CLASS
    group: Sign-in
    default: "Grocy\\Middleware\\Auth\\DefaultAuthMiddleware"
    description: >-
      Set to Grocy\Middleware\Auth\ReverseProxyAuthMiddleware to trust the user your reverse proxy sends, or Grocy\Middleware\Auth\LdapAuthMiddleware for LDAP.
---

# Grocy

Grocy is a groceries and household manager. It keeps track of what is in your fridge and pantry and when it goes off, writes your shopping list, plans meals from recipes and reminds you of chores.

## Features

- Stock with best-before dates, locations and barcode scanning
- Shopping lists that fill themselves from minimum stock
- Recipes, meal plans and "what can I cook with what I have"
- Chores, tasks, batteries and equipment manuals
- Works on phones, with apps and a REST API
- Many languages and currencies

## How to use

1. Sign in with `admin` / `admin` and change the password at once.
2. Add your products and where you keep them.
3. Scan or add what you buy, and let Grocy write the shopping list.

## Before you install

Grocy starts with its well-known login, `admin` / `admin`. Sign in at `http://[ZIMAOS-IP-ADDRESS]:7298` right after installing and change the password (gear icon > Manage users > edit admin). Every Grocy setting in `data/config.php` can also be set as a `GROCY_` variable in the app settings; currency, language and feature switches are in the Variables tab. Everything is kept in `/DATA/AppData/grocy/config`; back it up. The app is ready about 20 seconds after it starts.
