---
screenshots: [Dashboard, Patching, Reporting, SSH terminal]
site: https://patchmon.net
keywords: [patch management, linux updates, servers, updates, monitoring]
services:
  - { name: Web App, path: /, icon: globe }
  - { name: API docs, path: /api-docs, icon: code }
variables:
  - name: CORS_ORIGIN
    group: Server
    default: ""
    description: >-
      Other addresses PatchMon may be opened at, separated by commas, like
      https://patchmon.example.com. PatchMon only answers on PUBLIC_URL and
      these.
  - name: TRUST_PROXY
    group: Server
    default: "true"
    description: >-
      Set to false only when PatchMon is open to the internet with no
      reverse proxy in front of it.
  - name: TRUSTED_PROXY_RANGES
    group: Server
    default: ""
    description: >-
      The addresses of your reverse proxies, separated by commas, like
      10.0.0.0/8. Blank trusts every private address. Set it when proxies
      are chained, like Cloudflare in front of Nginx Proxy Manager.
  - name: ENABLE_HSTS
    group: Server
    default: "false"
    description: >-
      Set to true to tell browsers to always use https. Only when PatchMon
      is behind an https domain.
  - name: FRONTEND_URL
    group: Server
    default: ""
    description: >-
      The address to send people to after they sign out of OIDC, if it isn't
      PUBLIC_URL.
  - name: LOG_LEVEL
    group: Server
    default: "info"
    description: >-
      How much PatchMon writes to the log: debug, info, warn or error.
  - name: ENABLE_LOGGING
    group: Server
    default: "true"
    description: >-
      Set to false to stop PatchMon writing to the log.
  - name: GUACD_LOG_LEVEL
    group: Server
    default: "info"
    description: >-
      How much the remote desktop helper writes to the log: error, warning,
      info, debug or trace.
  - name: GOMEMLIMIT
    group: Server
    default: "256MiB"
    description: >-
      A soft memory limit for the PatchMon server, like 512MiB for a large
      fleet.
  - name: DEFAULT_USER_ROLE
    group: Users and sign-in
    default: "user"
    description: >-
      The role new users get: user, readonly, host_manager or admin.
  - name: MAX_LOGIN_ATTEMPTS
    group: Users and sign-in
    default: "5"
    description: >-
      Wrong passwords in a row before an account is locked.
  - name: LOCKOUT_DURATION_MINUTES
    group: Users and sign-in
    default: "15"
    description: >-
      How long a locked account stays locked, in minutes.
  - name: SESSION_INACTIVITY_TIMEOUT_MINUTES
    group: Users and sign-in
    default: "30"
    description: >-
      Minutes without clicks or typing before you are signed out. 0 turns it
      off.
  - name: AUTH_BROWSER_SESSION_COOKIES
    group: Users and sign-in
    default: "false"
    description: >-
      Set to true to sign everyone out when they close the browser.
  - name: JWT_EXPIRES_IN
    group: Users and sign-in
    default: "1h"
    description: >-
      How long a sign-in lasts before it is renewed, like 30m, 1h or 7d.
  - name: MAX_TFA_ATTEMPTS
    group: Users and sign-in
    default: "5"
    description: >-
      Wrong two-factor codes in a row before two-factor sign-in is locked.
  - name: TFA_LOCKOUT_DURATION_MINUTES
    group: Users and sign-in
    default: "30"
    description: >-
      How long two-factor sign-in stays locked, in minutes.
  - name: TFA_REMEMBER_ME_EXPIRES_IN
    group: Users and sign-in
    default: "30d"
    description: >-
      How long a device marked as trusted skips the two-factor code.
  - name: TFA_MAX_REMEMBER_SESSIONS
    group: Users and sign-in
    default: "5"
    description: >-
      How many trusted devices each user may have.
  - name: PASSWORD_MIN_LENGTH
    group: Password rules
    default: "8"
    description: >-
      The shortest password allowed.
  - name: PASSWORD_REQUIRE_UPPERCASE
    group: Password rules
    default: "true"
    description: >-
      Set to false to allow passwords with no capital letter.
  - name: PASSWORD_REQUIRE_LOWERCASE
    group: Password rules
    default: "true"
    description: >-
      Set to false to allow passwords with no small letter.
  - name: PASSWORD_REQUIRE_NUMBER
    group: Password rules
    default: "true"
    description: >-
      Set to false to allow passwords with no number.
  - name: PASSWORD_REQUIRE_SPECIAL
    group: Password rules
    default: "true"
    description: >-
      Set to false to allow passwords with no symbol.
  - name: OIDC_ENABLED
    group: Sign in with OIDC
    default: "false"
    description: >-
      Set to true to sign in with your own sign-in server (Authentik,
      Keycloak, Pocket ID...). The issuer, client id, client secret and
      redirect address are then needed.
  - name: OIDC_ISSUER_URL
    group: Sign in with OIDC
    default: ""
    description: >-
      Your sign-in server's issuer address, like
      https://auth.example.com/application/o/patchmon/.
  - name: OIDC_CLIENT_ID
    group: Sign in with OIDC
    default: ""
    description: >-
      The client id from your sign-in server.
  - name: OIDC_CLIENT_SECRET
    group: Sign in with OIDC
    default: ""
    description: >-
      The client secret from your sign-in server.
  - name: OIDC_REDIRECT_URI
    group: Sign in with OIDC
    default: ""
    description: >-
      The address your sign-in server sends people back to: your PUBLIC_URL
      plus /api/v1/auth/oidc/callback.
  - name: OIDC_SCOPES
    group: Sign in with OIDC
    default: "openid email profile groups"
    description: >-
      The scopes to ask for, separated by spaces.
  - name: OIDC_AUTO_CREATE_USERS
    group: Sign in with OIDC
    default: "false"
    description: >-
      Set to true to make a PatchMon user the first time someone signs in.
  - name: OIDC_DEFAULT_ROLE
    group: Sign in with OIDC
    default: "user"
    description: >-
      The role users made by OIDC sign-in get.
  - name: OIDC_DISABLE_LOCAL_AUTH
    group: Sign in with OIDC
    default: "false"
    description: >-
      Set to true to turn password sign-in off, so only OIDC works.
  - name: OIDC_BUTTON_TEXT
    group: Sign in with OIDC
    default: "Login with SSO"
    description: >-
      The words on the sign-in button.
  - name: OIDC_SESSION_TTL
    group: Sign in with OIDC
    default: "600"
    description: >-
      Seconds a sign-in attempt may take before it must start again.
  - name: OIDC_POST_LOGOUT_URI
    group: Sign in with OIDC
    default: ""
    description: >-
      Where to go after signing out. Blank means the PatchMon sign-in page.
  - name: OIDC_ENFORCE_HTTPS
    group: Sign in with OIDC
    default: "true"
    description: >-
      Set to false to allow OIDC over plain http on your home network.
  - name: OIDC_TRUST_UNVERIFIED_EMAIL
    group: Sign in with OIDC
    default: "false"
    description: >-
      Set to true to match users by email even when the sign-in server
      hasn't checked it.
  - name: OIDC_SYNC_ROLES
    group: Sign in with OIDC
    default: "false"
    description: >-
      Set to true to give PatchMon roles from the groups your sign-in server
      sends (the five groups below).
  - name: OIDC_SUPERADMIN_GROUP
    group: Sign in with OIDC
    default: ""
    description: >-
      The group whose members become super admins.
  - name: OIDC_ADMIN_GROUP
    group: Sign in with OIDC
    default: ""
    description: >-
      The group whose members become admins.
  - name: OIDC_HOST_MANAGER_GROUP
    group: Sign in with OIDC
    default: ""
    description: >-
      The group whose members become host managers.
  - name: OIDC_USER_GROUP
    group: Sign in with OIDC
    default: ""
    description: >-
      The group whose members become users.
  - name: OIDC_READONLY_GROUP
    group: Sign in with OIDC
    default: ""
    description: >-
      The group whose members can only look.
  - name: PATCH_RUN_STALL_TIMEOUT_MIN
    group: Patching and reports
    default: "30"
    description: >-
      Minutes a patch run may stay running before it is marked as timed out.
      At least 5.
  - name: AGENT_REPORTS_RETENTION_DAYS
    group: Patching and reports
    default: "30"
    description: >-
      Days to keep agent activity before it is cleaned up, from 7 to 365.
  - name: JSON_BODY_LIMIT
    group: Limits
    default: "5mb"
    description: >-
      The biggest request the web app may send.
  - name: AGENT_UPDATE_BODY_LIMIT
    group: Limits
    default: "5mb"
    description: >-
      The biggest package report an agent may send.
  - name: COMPLIANCE_BODY_LIMIT
    group: Limits
    default: "20mb"
    description: >-
      The biggest compliance scan result an agent may send. The gateway
      allows up to 50mb.
  - name: AGENT_PING_BODY_LIMIT
    group: Limits
    default: "64kb"
    description: >-
      The biggest check-in an agent may send.
  - name: RATE_LIMIT_WINDOW_MS
    group: Limits
    default: "900000"
    description: >-
      The time window for the general request limit, in milliseconds.
  - name: RATE_LIMIT_MAX
    group: Limits
    default: "5000"
    description: >-
      Requests one address may make in that window.
  - name: AUTH_RATE_LIMIT_WINDOW_MS
    group: Limits
    default: "600000"
    description: >-
      The time window for the sign-in limit, in milliseconds.
  - name: AUTH_RATE_LIMIT_MAX
    group: Limits
    default: "500"
    description: >-
      Sign-in requests one address may make in that window.
  - name: AGENT_RATE_LIMIT_WINDOW_MS
    group: Limits
    default: "60000"
    description: >-
      The time window for the agent limit, in milliseconds.
  - name: AGENT_RATE_LIMIT_MAX
    group: Limits
    default: "1000"
    description: >-
      Agent requests one address may make in that window.
  - name: PASSWORD_RATE_LIMIT_WINDOW_MS
    group: Limits
    default: "900000"
    description: >-
      The time window for password changes, in milliseconds.
  - name: PASSWORD_RATE_LIMIT_MAX
    group: Limits
    default: "5"
    description: >-
      Password changes one address may make in that window.
  - name: DB_CONNECTION_LIMIT
    group: Limits
    default: "30"
    description: >-
      The most database connections PatchMon opens.
  - name: DB_CONNECT_TIMEOUT
    group: Limits
    default: "10"
    description: >-
      Seconds to wait for a database connection.
  - name: DB_TRANSACTION_LONG_TIMEOUT
    group: Limits
    default: "60000"
    description: >-
      Milliseconds a long database job may take.
---

# PatchMon

PatchMon watches the packages on all your Linux servers and helps you keep them up to date. A small agent on each server reports to PatchMon on its own schedule, so the servers need no open ports. This is PatchMon in a single container, with one port and one data folder. PostgreSQL, Redis and the Guacamole remote desktop helper are inside, and the passwords and secret keys are made for you on first start.

## Features

- One dashboard for every server, with outdated and security updates
- Test a patch run first, approve it, then watch it live
- Scheduled patching with maintenance windows
- Package, repository and Docker container lists for every host
- CIS and Docker Bench compliance scans
- Alerts when a host goes down or needs updates
- SSH terminal and Windows remote desktop in the browser
- Users, roles and sign-in with OIDC (Authentik, Pocket ID...)
- Agents for Linux (apt, dnf, yum, apk, pacman), FreeBSD and Windows

## How to use

1. Open PatchMon from your dashboard.
2. Create the admin account.
3. In Settings, check that the Server URL is your `PUBLIC_URL`.
4. Click Add Host and run the install command it shows on each server.

## Before you install

**You must set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7323`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7323`. PatchMon only answers on that address (add others in `CORS_ORIGIN`), and your servers' agents report to it, so they must be able to reach it. Until it is set, PatchMon shows a short note instead of the app. After you create the admin account, set Settings, Server URL to the same address. Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default. The first start takes about three minutes. Keep `state/secrets.env` in the data folder with your backups: it holds the key that saved SSH, RDP and AI credentials are encrypted with.
