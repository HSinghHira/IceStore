---
site: https://quizdock.github.io/
source: https://github.com/quizdock/quizdock
screenshots: [Host console, Big screen, Quiz editor, Player phone]
keywords: [quiz, live quiz, trivia, classroom, game show, polls, Kahoot, Mentimeter, Quizizz]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: APP_NAME
    group: Branding
    default: "QuizDock"
    description: >-
      Brand name shown in the header, tab title and share text.
  - name: APP_LOGO_URL
    group: Branding
    default: ""
    description: >-
      Logo served from somewhere else (a CDN, a path outside branding/). Empty by default, which is the usual setup: the logo is then looked up in the mounted branding/ folder.
  - name: APP_FEEDBACK_URL
    group: Branding
    default: ""
    description: >-
      Where the home page's "Report a bug" and similar links lead. Empty: the QuizDock repository, its forms filled in with the version, the browser and the language (translations fixed on Weblate), and an invitation to star it on GitHub.
  - name: APP_PUBLIC_URL
    group: Network and invitations
    default: ""
    description: >-
      The address players type or scan (QR code, join link), like http://[ZIMAOS-IP-ADDRESS]:7595 or your own domain. Empty: pick it in the host console.
  - name: HOST_LAN_IPS
    group: Network and invitations
    default: ""
    description: >-
      Your ZimaOS IP address (bare IP, comma-separated for several), offered in the console as an invitation address. The app cannot see it from inside its container.
  - name: TRUST_PROXY
    group: Network and invitations
    default: ""
    description: >-
      Which hops may speak for the client through X-Forwarded-For / X-Forwarded-Proto (client address of the wrong-PIN limit, Secure session cookie). Default: a peer on a private address.
  - name: LOBBY_LISTING
    group: Lobbies and access
    default: "listed"
    description: >-
      listed (this image) shows the open lobbies on the home page, joined in one click. unlisted means a lobby is reached by its PIN, link or QR code only.
  - name: SOLO_LISTING
    group: Lobbies and access
    default: "listed"
    description: >-
      Whether the home page lists, under the open lobbies, the quizzes their hosts offer to play alone, started in one click by any visitor allowed to join a lobby: listed. Each host chooses, quiz by quiz, in its settings (none is offered otherwise); a solo game keeps nothing.
  - name: AUTH_MODE
    group: Lobbies and access
    default: "none"
    description: >-
      none = local mode (no IdP, single host seat); oidc = sign-in with any OpenID Connect provider, the session held by the backend.
  - name: ALLOW_ANONYMOUS_PARTICIPANTS
    group: Lobbies and access
    default: "false"
    description: >-
      AUTH_MODE=oidc only: true lets hosts open a game to participants without an account, the PIN and a nickname alone — chosen at each launch.
  - name: OIDC_ISSUER
    group: Sign-in with OpenID Connect
    default: ""
    description: >-
      iss expected in tokens (your provider's issuer URL). Required when AUTH_MODE=oidc.
  - name: OIDC_CLIENT_ID
    group: Sign-in with OpenID Connect
    default: "quiz-dock-frontend"
    description: >-
      The client registered with your provider.
  - name: OIDC_CLIENT_SECRET
    group: Sign-in with OpenID Connect
    default: ""
    description: >-
      Its secret, for a confidential client. Unset: a public client, protected by PKCE.
  - name: OIDC_INTERNAL_URL
    group: Sign-in with OpenID Connect
    default: ""
    description: >-
      Where the backend reaches the provider when the browser's address is not reachable from its network (Docker): discovery, tokens and keys go through it. Defaults to the host of OIDC_JWKS_URI when that one points elsewhere than the issuer.
  - name: OIDC_SCOPE
    group: Sign-in with OpenID Connect
    default: "openid profile email"
    description: >-
      Scopes asked at sign-in, space-separated. Add the one that brings the roles if your provider needs it (Authentik: entitlements), and offline_access if it gives a refresh token only then (Authentik).
  - name: OIDC_ROLES_CLAIM
    group: Sign-in with OpenID Connect
    default: "roles"
    description: >-
      Dotted path to the roles array in the ID token (e.g. roles, groups).
  - name: OIDC_NAME_CLAIM
    group: Sign-in with OpenID Connect
    default: ""
    description: >-
      Dotted path to the display-name claim (e.g. the standard nickname).
  - name: OIDC_AUDIENCE
    group: Sign-in with OpenID Connect
    default: ""
    description: >-
      Expected aud. Left unset = audience check skipped.
  - name: QUIZ_STORE_URL
    group: Community store
    default: ""
    description: >-
      Comma-separated registry URLs of the community store. Leave unset or empty to hide the community page and prevent all outgoing store requests.
  - name: QUIZ_STORE_HOSTS
    group: Community store
    default: "github.com,release-assets.githubusercontent.com"
    description: >-
      Additional exact host names allowed for source indexes, artifacts and redirects. Registry hosts are allowed automatically.
  - name: MEDIA_MAX_BYTES
    group: Limits
    default: "10485760"
    description: >-
      Max size of an uploaded image, in bytes. Default 10 MiB.
  - name: MEDIA_MAX_VIDEO_MB
    group: Limits
    default: "50"
    description: >-
      Max size of an uploaded video, in MB. The editor converts to MP4 H.264 + AAC and compresses a long video to fit.
  - name: MEDIA_MAX_AUDIO_MB
    group: Limits
    default: "10"
    description: >-
      Max size of an uploaded audio file, in MB. The editor converts to M4A (AAC).
  - name: IMPORT_MAX_BYTES
    group: Limits
    default: "52428800"
    description: >-
      Max size of an imported quiz bundle (zip), in bytes. Default 50 MiB.
  - name: MEDIA_LIBRARY_LINKS
    group: Limits
    default: ""
    description: >-
      The free media libraries the editor links to: a JSON list of {"name", "url", "kinds"} (kinds among image, video, audio), or none to hide them (an instance without Internet). Default, open licences only and several per kind: OpenSoundLibrary, Freesound, ccMixter, Openverse, Wikimedia Commons, NASA Image and Video Library, Internet Archive.
  - name: GAME_READ_DELAY_MS
    group: Game pace
    default: "3000"
    description: >-
      Reading window shown before a question's timer starts, in milliseconds.
  - name: GAME_ALL_ANSWERED_DELAY_MS
    group: Game pace
    default: "1000"
    description: >-
      Once every participant has answered, how long the question stays before its answer is revealed, in milliseconds.
  - name: GAME_AUTO_ADVANCE_MS
    group: Game pace
    default: "5000"
    description: >-
      Automatic mode: time spent on a reveal or a content slide before moving on, unless the question or slide sets its own, in milliseconds.
  - name: GAME_MEDIA_WAIT_S
    group: Game pace
    default: "10"
    description: >-
      How long the lobby waits at most, before a question, for the devices that play its audio or video to load it (the host can start anyway), in seconds. 0 never waits.
  - name: LIVE_MOTION
    group: Game pace
    default: "on"
    description: >-
      Transitions between steps on the projection and the phones, as a new lobby starts: the previous background fades out, the step comes in, the standings slide. off for old projectors or low-end devices.
  - name: ADMIN_TOKEN
    group: Administration
    default: ""
    description: >-
      Made on the first start and shown in the CREDENTIALS box (kept in icestore/secrets.env). Set your own here to replace it; at least 32 characters, or QuizDock ignores it.
  - name: ADMIN_WEB_SCOPE
    group: Administration
    default: "read"
    description: >-
      What the web administration may change in the Instance domain (settings, accounts, host seat): read shows everything and changes nothing; write lets administrators change the C2–C4 settings and run the instance operations, each critical one confirmed. Media and quizzes are not concerned.
  - name: ADMIN_LOCK
    group: Administration
    default: ""
    description: >-
      Variables the web administration may never change, whatever ADMIN_WEB_SCOPE says: comma-separated names (e.g. APP_NAME,MEDIA_MAX_VIDEO_MB).
  - name: SETUP_WIZARD
    group: Administration
    default: "offer"
    description: >-
      skip = a fresh instance starts set up: no setup token in the logs, no wizard, nothing to give before hosting — for a throwaway trial, such as the one-click Render deploy. qd setup.reopen still opens the wizard.
  - name: UPDATE_CHECK
    group: Administration
    default: "true"
    description: >-
      The administration and quizdock status say when a newer stable release of QuizDock is out: the server asks GitHub (api.github.com) once a day, an hour later after a failure. Nothing is installed: the update stays ./quizdock upgrade.
---

# QuizDock

QuizDock is a free and open source live quiz platform for classrooms, teams and events, like Kahoot. The host runs the game from a console, the questions show on a big screen, and every player answers on their own phone after joining with a PIN or a QR code. It works without Internet. PostgreSQL and Redis run inside this one app.

## Features

- Live games with a PIN, a QR code and a lobby
- Big screen view for a projector or TV
- Quiz editor with images, video, sound and slides
- Many question types, timers and scoring
- Solo play and results kept in your own database
- Web administration, statistics and 15 languages

## How to use

1. Open the app log. The CREDENTIALS box shows the admin token.
2. Open the app. The setup wizard asks for the token the first time.
3. Make a quiz, open a lobby and show the PIN to your players.
4. Players open `http://[ZIMAOS-IP-ADDRESS]:7595` on their phones and type the PIN, or scan the QR code.

## Before you install

The admin token is made on the first start and shown in the CREDENTIALS box in the app log. QuizDock runs in local mode: one host at a time signs in with a name, with no accounts. To let people sign in with your own identity provider, set `AUTH_MODE=oidc` and the `OIDC_*` settings.
