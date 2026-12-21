---
site: https://mediacms.io/
source: https://github.com/mediacms-io/mediacms
keywords: [video hosting, video sharing, media, streaming, YouTube, Vimeo]
screenshots: [Home, Video page, Embed a video]
services:
  - { name: Web Site, path: /, icon: globe }
  - { name: Admin, path: /admin/, icon: monitor }
variables:
  - name: REGISTER_ALLOWED
    group: Accounts
    default: "true"
    description: >-
      Show the Register button. Set false so only the admin can add people.
  - name: USERS_CAN_SELF_REGISTER
    group: Accounts
    default: "true"
    description: >-
      Let people make their own account. Set false to allow only accounts
      the admin makes.
  - name: USERS_NEEDS_TO_BE_APPROVED
    group: Accounts
    default: "false"
    description: >-
      New accounts must be approved by an admin before they can sign in.
  - name: GLOBAL_LOGIN_REQUIRED
    group: Accounts
    default: "false"
    description: >-
      Make the whole site visible to signed-in people only.
  - name: ALLOW_ANONYMOUS_USER_LISTING
    group: Accounts
    default: "true"
    description: >-
      Let visitors who are not signed in see the list of members.
  - name: CAN_ADD_MEDIA
    group: Media
    default: "all"
    description: >-
      Who may upload: all (every signed-in person), email_verified, or
      advancedUser (people an admin marked as trusted, and admins).
  - name: PORTAL_WORKFLOW
    group: Media
    default: "public"
    description: >-
      What new uploads are: public, unlisted, or private (until an editor
      or admin makes them public).
  - name: CAN_COMMENT
    group: Media
    default: "all"
    description: >-
      Who may comment: all, email_verified or advancedUser.
  - name: CAN_LIKE_MEDIA
    group: Media
    default: "true"
    description: >-
      Show the like and dislike buttons.
  - name: UPLOAD_MAX_SIZE_MB
    group: Media
    default: ""
    description: >-
      The biggest upload in MB. Empty means about 4 GB.
  - name: PORTAL_DESCRIPTION
    group: General
    default: ""
    description: >-
      A short description of your site, for search engines.
  - name: TIME_ZONE
    group: General
    default: ""
    description: >-
      The time zone MediaCMS uses, like Europe/Berlin. Empty means the
      ZimaOS time zone (TZ).
  - name: SECRET_KEY
    group: General
    default: ""
    description: >-
      Signs sign-in cookies. Empty means the one made on the first start
      (in secrets.env in the data folder).
  - name: EMAIL_HOST
    group: Email
    default: ""
    description: >-
      Your mail server, like smtp.gmail.com, for sign-up and password reset
      emails.
  - name: EMAIL_PORT
    group: Email
    default: "587"
    description: >-
      The mail server port.
  - name: EMAIL_HOST_USER
    group: Email
    default: ""
    description: >-
      The mail server user name.
  - name: EMAIL_HOST_PASSWORD
    group: Email
    default: ""
    description: >-
      The mail server password.
  - name: EMAIL_USE_TLS
    group: Email
    default: "true"
    description: >-
      Use STARTTLS with the mail server.
  - name: DEFAULT_FROM_EMAIL
    group: Email
    default: ""
    description: >-
      The address emails come from.
  - name: ADMIN_EMAIL_LIST
    group: Email
    default: ""
    description: >-
      Admin addresses that get notices (new uploads, reports), comma
      separated.
  - name: DEBUG
    group: General
    default: "False"
    description: >-
      Set True only to see error details while fixing a problem.
---

# MediaCMS

MediaCMS is a video and media sharing site you host yourself. Upload videos, audio, pictures and documents; MediaCMS makes every video play well on any device in several sizes, with adaptive streaming, thumbnails and subtitles. People can browse, search, comment, like and make playlists, and you decide who may upload and who may see what. PostgreSQL and Redis are built in, so it is one container with nothing else to set up.

## Features

- Videos, audio, pictures and PDFs, with categories, tags and search
- Videos made in several sizes with HLS adaptive streaming
- Playlists, comments, likes, subtitles and chapters
- Public, private or unlisted media, and a workflow for review
- Roles for who may upload, comment or register
- Embed codes, RSS feeds and a REST API

## How to use

1. Set `PUBLIC_URL` to your ZimaOS IP before you install.
2. Open `http://[ZIMAOS-IP-ADDRESS]:7175` and sign in as `admin` with the password from the app log (CREDENTIALS).
3. Press **Upload media** and add your first video.
4. Change who may sign up and upload with the settings in the Variables tab.

## Before you install

**Set `PUBLIC_URL`.** Replace `[ZIMAOS-IP-ADDRESS]` with the IP address of this ZimaOS, like `http://192.168.1.20:7175`, or your https domain if MediaCMS is behind a reverse proxy. The site opens at any address, but links in emails, feeds and shares use this one.

**Anyone who opens the site can sign up and upload by default.** For a private site add `REGISTER_ALLOWED=false`, `USERS_CAN_SELF_REGISTER=false` and `CAN_ADD_MEDIA=advancedUser` in the app settings, or `GLOBAL_LOGIN_REQUIRED=true` to hide everything from visitors.

The first admin password is in the **CREDENTIALS** box in the app logs and in `.admin_password` in `/DATA/AppData/mediacms/data` (open it with the Files app). Uploads and the videos MediaCMS makes from them are in `/DATA/AppData/mediacms/media` and need plenty of disk space; making videos uses a lot of CPU. MediaCMS runs on amd64 (Intel and AMD) only. More optional settings are in the Variables tab; add them in the app settings.
