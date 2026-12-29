---
name: app-request
description: Use when the user types /app-request, pastes a link to an IceStore GitHub issue titled "[App request] ...", or asks to handle, answer, reply to or close an app request. Reads the issue, adds the app with the icestore skill, waits until the store build is green and the app page and badges answer, then replies on the issue with the IceStore app badge (one Markdown image link) and what was set up, and closes it. Also used for any reply on an app-request issue, including declines.
---

# /app-request: add a requested app and answer the issue

App requests are GitHub issues on `HSinghHira/IceStore` from the
"App request" form (title `[App request] <Name>`, fields: App name, Project
link, What do you use it for?). Some requesters are the app's author and give
image, ports, data paths and health endpoints in the issue; check them against
upstream anyway.

## Steps

1. **Read the issue**: `gh issue view <n> -R HSinghHira/IceStore --json title,body,comments,state,author`.
2. **Skip duplicates**: if `Apps/<slug>/` already exists, reply with the badge
   (below) and close; nothing to build.
3. **Add the app** with the `icestore` skill (port, compose, README, icon,
   screenshots, checker, MOS preview, `tools/ship_app.sh`). Screenshots the
   requester links to are upstream's own and may be used.
4. **Wait for it to be live** before replying:
   - `gh run list -R HSinghHira/IceStore --commit <sha>`: "Build and publish
     app store" (and `Build <app>` for wrapper/AIO apps) finished with success.
   - `https://icestore.app/app/<slug>/`,
     `https://icestore.app/app-badge/<slug>.svg` and
     `https://icestore.app/app-badge/light/<slug>.svg` answer 200
     (`curl -s -o /dev/null -w "%{http_code}"`).
   - Wrapper/AIO: the GHCR package `ghcr.io/hsinghhira/<slug>` is public;
     say so in the reply only if it is, otherwise tell the user to flip it.
5. **Reply and close**: write the reply to a file in the scratchpad, then
   `gh issue comment <n> -R HSinghHira/IceStore --body-file <file>` and
   `gh issue close <n> -R HSinghHira/IceStore` (a file avoids shell quoting
   trouble with backticks).

## The reply

**Always start with the app badge, exactly this shape** (slug =
the `Apps/` folder name):

```markdown
[![<slug> on IceStore](https://icestore.app/app-badge/light/<slug>.svg)](https://icestore.app/app/<slug>/)
```

One line, one Markdown badge, put at the top of the comment exactly as shown
(only the slug swapped in). Use plain Markdown, never HTML (`<a>`,
`<picture>`, `<img>`): the HTML tags reach the issue as escape characters
(`&lt;a href=...`) and show as text instead of a badge. Never the two
`#gh-dark-mode-only` / `#gh-light-mode-only` images either: GitHub shows both
of them in issue comments. Before posting, check the reply file has no `&lt;`,
`&gt;` or `&quot;` in it (`grep -n '&lt;\|&gt;\|&quot;' <file>`).

Then a short thank-you and a list of what was set up, in plain words:

- the image and tag, and that the daily bumper follows new tags (or that the
  image is built by IceStore, for wrapper/AIO apps);
- the published port(s) and what each is for;
- what is kept in the app's data folder;
- per-install secrets or first-login details (where they appear, never the
  values);
- how many screenshots, and from where;
- which ready-made bundles it joined (icestore skill step 6e), if any;
- that it also shows on CasaOS, ReCasaOS, Homeio and MOS Hub.

If the requester is the author, mention the badge can go in their README.

## Declining

When an app can't become an IceStore app (not self-hostable, needs Docker
itself, a duplicate of an app already in the store), reply with the reason in
one or two sentences, no badge, and close as "not planned"
(`gh issue close <n> --reason "not planned"`). If it fits the roadmap
instead, add it there with the `roadmap` skill and say so.

## Fixing an earlier reply

A reply already posted without the badge, or with an HTML badge that shows as
escaped text: edit it rather than posting a second one: `gh api repos/HSinghHira/IceStore/issues/comments/<id> -X PATCH -F body=@<file>`
(the id is from `gh api repos/HSinghHira/IceStore/issues/<n>/comments`).
