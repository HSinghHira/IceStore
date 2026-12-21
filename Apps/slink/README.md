---
source: https://github.com/andrii-kryvoviaz/slink
keywords: [image hosting, image sharing, sharex, screenshots, Imgur]
screenshots: [Image page with resize and filters, Image details]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ORIGIN
    group: Address
    default: ""
    description: >-
      Your public address, like https://img.example.com, when Slink is behind a reverse proxy. Empty follows the address the browser used.
  - name: ADMIN_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The first admin's password. Empty uses the one made on the first start (CREDENTIALS box in the app log). Only used when the admin is made.
  - name: ADMIN_USERNAME
    group: Sign-in
    default: "admin"
    description: >-
      The first admin's user name.
  - name: USER_ALLOW_REGISTRATION
    group: Sign-in
    default: "true"
    description: >-
      false turns off sign-ups.
  - name: USER_ALLOW_GUEST_UPLOADS
    group: Sign-in
    default: "false"
    description: >-
      true lets people upload without an account.
  - name: USER_ALLOW_UNAUTHENTICATED_ACCESS
    group: Sign-in
    default: "true"
    description: >-
      false hides the explore page and other public pages from people who are not logged in.
  - name: USER_REQUIRE_AUTH_FOR_MEDIA_SHARES
    group: Sign-in
    default: "false"
    description: >-
      true means people must log in to open a shared image.
  - name: USER_REQUIRE_AUTH_FOR_COLLECTION_SHARES
    group: Sign-in
    default: "false"
    description: >-
      true means people must log in to open a shared collection.
  - name: USER_PASSWORD_MIN_LENGTH
    group: Sign-in
    default: "6"
    description: >-
      The shortest password allowed.
  - name: USER_PASSWORD_REQUIREMENTS
    group: Sign-in
    default: "15"
    description: >-
      Character kinds a password needs, added up: 1 numbers, 2 lower case, 4 upper case, 8 symbols.
  - name: REQUIRE_SSL
    group: Sign-in
    default: "false"
    description: >-
      true when Slink is only opened over HTTPS.
  - name: OAUTH_VERIFY_SSL
    group: Sign-in
    default: "true"
    description: >-
      false skips certificate checks for sign-in providers, only for self-signed test setups.
  - name: IMAGE_CHUNK_SIZE
    group: Images
    default: "2M"
    description: >-
      Upload chunk size, 1M to 25M.
  - name: IMAGE_STRIP_EXIF_METADATA
    group: Images
    default: "true"
    description: >-
      Removes camera and location details from uploads.
  - name: IMAGE_ALLOW_ONLY_PUBLIC_IMAGES
    group: Images
    default: "false"
    description: >-
      true makes every upload public.
  - name: IMAGE_COMPRESSION_QUALITY
    group: Images
    default: "80"
    description: >-
      JPEG quality, 1 to 100.
  - name: IMAGE_ENABLE_DEDUPLICATION
    group: Images
    default: "true"
    description: >-
      Spots images that were already uploaded.
  - name: IMAGE_FORCE_FORMAT_CONVERSION
    group: Images
    default: "false"
    description: >-
      true converts every upload to IMAGE_TARGET_FORMAT.
  - name: IMAGE_TARGET_FORMAT
    group: Images
    default: "webp"
    description: >-
      webp, avif or jpeg.
  - name: IMAGE_CONVERT_ANIMATED_IMAGES
    group: Images
    default: "false"
    description: >-
      true also converts animated GIFs.
  - name: SHARE_ENABLE_URL_SHORTENING
    group: Sharing
    default: "true"
    description: >-
      Makes short links for shared images.
  - name: SHARE_SHORT_URL_LENGTH
    group: Sharing
    default: "8"
    description: >-
      Length of short links, 4 to 32.
  - name: STORAGE_PROVIDER
    group: Storage
    default: "local"
    description: >-
      local, smb or s3.
  - name: SMB_HOST
    group: Storage
    default: ""
    description: >-
      SMB server, for the smb provider.
  - name: SMB_SHARE
    group: Storage
    default: ""
    description: >-
      SMB share name.
  - name: SMB_WORKGROUP
    group: Storage
    default: "workgroup"
    description: >-
      SMB workgroup.
  - name: SMB_USERNAME
    group: Storage
    default: ""
    description: >-
      SMB user.
  - name: SMB_PASSWORD
    group: Storage
    default: ""
    description: >-
      SMB password.
  - name: AMAZON_S3_BUCKET
    group: Storage
    default: ""
    description: >-
      S3 bucket, for the s3 provider.
  - name: AMAZON_S3_REGION
    group: Storage
    default: ""
    description: >-
      Bucket region; empty means auto for S3-compatible services.
  - name: AMAZON_S3_ACCESS_KEY_ID
    group: Storage
    default: ""
    description: >-
      S3 access key.
  - name: AMAZON_S3_SECRET_ACCESS_KEY
    group: Storage
    default: ""
    description: >-
      S3 secret key.
  - name: AMAZON_S3_ENDPOINT
    group: Storage
    default: ""
    description: >-
      Address of an S3-compatible service like MinIO or Garage.
  - name: AMAZON_S3_USE_CUSTOM_PROVIDER
    group: Storage
    default: "false"
    description: >-
      true for S3-compatible services.
  - name: AMAZON_S3_FORCE_PATH_STYLE
    group: Storage
    default: "false"
    description: >-
      true when your S3-compatible service needs path-style addresses.
---

# Slink

Slink is an image sharing platform you host yourself. Upload pictures and screenshots, share them with private links, and keep them organised in collections and tags.

## Features

- Private links by default, with passwords and expiry dates
- Collections and nested tags, bookmarks and comments
- Resize, filters and format conversion for shared links
- Short links, ShareX uploads and an API with personal keys
- Several users, admin approval, guest uploads if you want them
- Sign in with OpenID Connect (Authentik, Keycloak, Pocket ID, Google)
- Local, SMB or S3 storage; dark mode and 9 languages

## How to use

1. Open the app log in ZimaOS and find the admin email and password in the CREDENTIALS box.
2. Open Slink from the ZimaOS dashboard and log in.
3. Upload an image and copy its link.

## Before you install

- **Change `ADMIN_EMAIL` to your own email** before the first start. The admin is made once with it, and a password made for this install, shown in the CREDENTIALS box in the app log.
- **New sign-ups need your approval** in the admin pages (`USER_APPROVAL_REQUIRED`).
- **The address follows your browser**, so Slink works on http://[ZIMAOS-IP-ADDRESS]:7124 from every device. Behind a reverse proxy, set `ORIGIN` to that address.
- The IceStore image is upstream's image plus a start script for the admin password and the address. Slink makes its own secret keys in `data/keys`.

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default. Many can also be changed in Slink's own admin settings, which win over these.
