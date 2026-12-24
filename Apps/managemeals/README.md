---
site: https://managemeals.com
source: https://github.com/managemeals/manage-meals-web
screenshots: [Recipes]
keywords: [recipes, recipe manager, meal planner, shopping list, cooking, recipe import, Paprika, Mealie, Tandoor]
services:
  - { name: ManageMeals, path: /, icon: globe }
variables:
  - name: PASSWORD_MIN_LENGTH
    group: Sign-up and accounts
    default: "6"
    description: >-
      Shortest password people may choose.
  - name: EMAIL_VERIFY_ENABLED
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true so new accounts must confirm their email. Needs the email
      settings below.
  - name: PUBLIC_EMAIL_VERIFY_ENABLED
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true together with EMAIL_VERIFY_ENABLED, so the web app tells
      people to check their email.
  - name: PUBLIC_MAIN_TITLE
    group: Look
    default: "ManageMeals"
    description: >-
      Name shown at the top of the app.
  - name: HELP_CONTACT_EMAIL
    group: Look
    default: ""
    description: >-
      Email shown on the help page.
  - name: ITEMS_PER_PAGE
    group: Look
    default: "20"
    description: >-
      Recipes shown on each page.
  - name: SMTP_HOST
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server for email checks and password resets, like smtp.example.com.
  - name: SMTP_PORT
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server port, like 587.
  - name: SMTP_USER
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server user name.
  - name: SMTP_PASS
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server password.
  - name: SMTP_DEFAULT_FROM
    group: Email (SMTP)
    default: ""
    description: >-
      Sender, like ManageMeals <meals@example.com>.
  - name: S3_ENDPOINT
    group: Image uploads (S3)
    default: ""
    description: >-
      S3 storage address for recipe images you upload, like https://s3.example.com.
      Imported recipes keep their image links without it.
  - name: S3_REGION
    group: Image uploads (S3)
    default: ""
    description: >-
      S3 region, like us-east-1.
  - name: S3_BUCKET
    group: Image uploads (S3)
    default: ""
    description: >-
      S3 bucket name.
  - name: S3_KEY
    group: Image uploads (S3)
    default: ""
    description: >-
      S3 access key.
  - name: S3_SECRET
    group: Image uploads (S3)
    default: ""
    description: >-
      S3 secret key.
  - name: MAX_FILE_SIZE_BYTES
    group: Image uploads (S3)
    default: "10485760"
    description: >-
      Largest image upload, in bytes. The default is 10 MB.
---

# ManageMeals

ManageMeals is a recipe manager. Paste a link to import a recipe from almost any cooking site, sort recipes into categories and tags, search them, plan your week and build shopping lists. This all-in-one image has MongoDB, Valkey, Typesense search and the recipe importer inside.

## Features

- Import recipes from a link, or write your own
- Categories, tags, favourites and full-text search
- Meal planner and shopping lists
- Share recipes and use a browser bookmarklet to import
- Several accounts on one install

## How to use

1. Open ManageMeals and choose Sign up to make your account.
2. Press + and paste the link of a recipe page to import it.
3. Set `USER_REGISTER_ENABLED` to `false` in the app settings so nobody else can sign up.

## Before you install

Open `http://[ZIMAOS-IP-ADDRESS]:7527` and sign up; anyone who can open the page can make an account until you set `USER_REGISTER_ENABLED` to `false`. `PUBLIC_URL` is only used for links in emails. The first start takes about two minutes. MongoDB 7 needs a processor with AVX on x86, or ARMv8.2 on ARM (not a Raspberry Pi 4). Upstream publishes its own images only as `latest`. More settings are in the Variables tab and are added in the app settings.
