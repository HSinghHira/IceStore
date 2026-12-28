---
site: https://www.ourboard.io
source: https://github.com/raimohanska/ourboard
keywords: [whiteboard, sticky notes, brainstorming, collaboration, kanban, Miro, Trello, retrospective]
variables:
  - name: REQUIRE_AUTH
    group: Sign-in
    default: "false"
    description: >-
      true makes everyone sign in before they can open any board.
  - name: GOOGLE_OAUTH_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Google OAuth client ID for Google sign-in.
  - name: GOOGLE_OAUTH_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Google OAuth client secret.
  - name: OIDC_CONFIG_URL
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect discovery address of your sign-in server, for generic OIDC
      sign-in.
  - name: OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      OIDC client ID.
  - name: OIDC_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      OIDC client secret.
  - name: OIDC_LOGOUT
    group: Sign-in
    default: ""
    description: >-
      Address to send people to when they sign out of OIDC.
  - name: COLLABORATIVE_EDITING
    group: Boards
    default: "opt-in"
    description: >-
      Collaborative text editing for new boards (true, false, opt-in or
      opt-in-authenticated).
  - name: BOARD_ALIAS_tutorial
    group: Boards
    default: ""
    description: >-
      Board id of the tutorial board copied for new users.
  - name: AWS_ACCESS_KEY_ID
    group: S3 storage
    default: ""
    description: >-
      AWS access key, to keep images and videos in S3 instead of the files folder.
  - name: AWS_SECRET_ACCESS_KEY
    group: S3 storage
    default: ""
    description: >-
      AWS secret access key.
  - name: AWS_ASSETS_BUCKET_URL
    group: S3 storage
    default: ""
    description: >-
      Address of the S3 bucket.
  - name: SESSION_SIGNING_SECRET
    group: Security
    default: ""
    description: >-
      Key that signs sign-in cookies. Blank uses the one made on the first start.
---

# OurBoard

OurBoard is an online whiteboard for teams. Add sticky notes, text, images and videos, group them in areas and connect them with arrows, and see everyone's changes live. Boards work offline in the browser and sync when you are back. Share a board by its link, or turn on Google or OpenID Connect sign-in to make boards that only some people can open.

## Features

- Sticky notes, text, images, videos and arrows
- Real-time editing with many people
- Works offline and syncs later
- Board history and undo
- Share by link, or limit boards to some people
- Optional Google or OIDC sign-in

## How to use

1. Set ROOT_URL to http://your ZimaOS IP:8476, then open OurBoard.
2. Make a board and add sticky notes, text and pictures.
3. Copy the board's link and send it to the people you work with.

## Before you install

Set ROOT_URL to your ZimaOS address before you make boards. Replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP address. Boards are open to anyone with the link. For private boards, add Google or OIDC sign-in in the app settings.
