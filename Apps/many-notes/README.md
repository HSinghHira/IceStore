---
source: https://github.com/brufdev/many-notes
keywords: [notes, note taking, markdown, vaults, knowledge base, Obsidian]
screenshots: [Note editor with links and tags]
services:
  - { name: Web App, path: /, icon: globe }
  - { name: Health, path: /healthcheck, icon: server }
variables:
  - name: APP_URL
    group: Address
    default: ""
    description: >-
      The address people open, like https://notes.example.com. Leave
      it empty to follow whatever address the browser used. Set it
      when you use a reverse proxy with HTTPS or sign-in providers.
  - name: APP_KEY
    group: Address
    default: ""
    description: >-
      Laravel's secret key. Made on the first start and kept in
      database/.icestore-secrets. Leave it empty; never change it
      afterwards.
  - name: SETTINGS_LOCAL_AUTH_ENABLED
    group: Sign-in
    default: "true"
    description: >-
      false hides the email and password login, so people can only sign
      in with a provider below. Set OIDC_POST_LOGOUT_REDIRECT_URI too.
  - name: OIDC_NAME
    group: Sign-in
    default: ""
    description: >-
      Name on the login button for your OpenID Connect provider (Pocket
      ID, Authentik, Keycloak, Authelia and others).
  - name: OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Client ID from your OpenID Connect provider.
  - name: OIDC_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Client secret from your OpenID Connect provider.
  - name: OIDC_BASE_URL
    group: Sign-in
    default: ""
    description: >-
      Your provider's address, like https://id.example.com.
  - name: OIDC_REDIRECT_URI
    group: Sign-in
    default: ""
    description: >-
      Many Notes' address followed by /oauth/oidc/callback, like
      http://[ZIMAOS-IP-ADDRESS]:7118/oauth/oidc/callback. Add the same
      address at your provider.
  - name: OIDC_SCOPES
    group: Sign-in
    default: ""
    description: >-
      Scopes to ask for when your provider needs others, like openid
      profile email groups.
  - name: OIDC_POST_LOGOUT_REDIRECT_URI
    group: Sign-in
    default: ""
    description: >-
      Where people go after logging out, like your provider's logout
      page. Needed when the password login is off.
  - name: GITHUB_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Client ID of a GitHub OAuth app, to sign in with GitHub. Other
      providers (GitLab, Google, Auth0, Slack and more) follow the same
      pattern; see upstream's OAuth guide.
  - name: GITHUB_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Client secret of the GitHub OAuth app.
  - name: GITHUB_REDIRECT_URI
    group: Sign-in
    default: ""
    description: >-
      Many Notes' address followed by /oauth/github/callback.
  - name: MAIL_MAILER
    group: Email
    default: ""
    description: >-
      smtp to send password reset and registration emails. Empty only
      writes them to the log.
  - name: MAIL_HOST
    group: Email
    default: ""
    description: >-
      Your email server, like smtp.gmail.com.
  - name: MAIL_PORT
    group: Email
    default: ""
    description: >-
      Your email server port, usually 587 or 465.
  - name: MAIL_USERNAME
    group: Email
    default: ""
    description: >-
      Login for your email server.
  - name: MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      Password for your email server.
  - name: MAIL_ENCRYPTION
    group: Email
    default: ""
    description: >-
      tls or ssl, as your email server needs.
  - name: MAIL_FROM_ADDRESS
    group: Email
    default: ""
    description: >-
      The address emails come from.
  - name: PHP_UPLOAD_MAX_FILE_SIZE
    group: Limits
    default: "500M"
    description: >-
      The largest file you can upload or import, like 1G. Set
      PHP_POST_MAX_SIZE to the same value.
  - name: PHP_POST_MAX_SIZE
    group: Limits
    default: "500M"
    description: >-
      The largest upload request. Keep it the same as
      PHP_UPLOAD_MAX_FILE_SIZE.
  - name: APP_DEBUG
    group: Logs
    default: "false"
    description: >-
      true shows full errors in the browser while you look into a
      problem. Turn it off again afterwards.
---

# Many Notes

Many Notes is a Markdown note-taking app for the browser. Notes live in vaults and are saved as plain Markdown files too, so you always have them outside the app, in the `vaults` folder.

## Features

- Several users, each with their own vaults
- Invite other users to a vault and work together, with live updates
- Fast search that forgives typos
- Markdown editor with automatic saving, templates, links, backlinks and tags
- Tree view of every folder and file, with actions in the right-click menu
- Export notes to PDF; import and export whole vaults as zip
- Sign in with OpenID Connect (Pocket ID, Authentik, Keycloak, Authelia), GitHub and more
- Light and dark theme, installable as an app

## How to use

1. Open Many Notes from the ZimaOS dashboard.
2. Register. The first account becomes the admin.
3. Make a vault, or start from the starter vault, and write.

## Before you install

- **There is no default login.** Open the page and register; the first account becomes the admin. Turn off sign-ups for others in the admin settings once your people have accounts.
- **The address follows your browser.** Many Notes works on http://[ZIMAOS-IP-ADDRESS]:7118 from every device with nothing to set. Behind a reverse proxy with HTTPS, or with a sign-in provider, set `APP_URL` to that address.
- **HTTPS unlocks a few extras**: copying code blocks and installing it as an app on a phone.
- The IceStore image is upstream's image plus a start script that makes the app's secret key on the first start (upstream's image has one key shared by everybody). It is kept in `database/.icestore-secrets`: back up the `database` and `vaults` folders together.

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default.
