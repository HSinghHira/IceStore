# The `cdn` branch (jsDelivr)

The website `https://icestore.hsinghhira.me/` sits behind Cloudflare, which
can answer an app store's own request with a browser check (HTTP 403).
ZimaOS, CasaOS, ReCasaOS and Homeio cannot pass that check. The `cdn` branch
holds the same generated store, and jsDelivr serves it straight from GitHub,
with no Cloudflare in between.

## Addresses

| What | Address |
|---|---|
| ZimaOS store (register this one) | `https://cdn.jsdelivr.net/gh/HSinghHira/IceStore@cdn/store.json` |
| CasaOS / ReCasaOS / Homeio zip | `https://cdn.jsdelivr.net/gh/HSinghHira/IceStore@cdn/store.zip` |
| Same zip, old name | `https://cdn.jsdelivr.net/gh/HSinghHira/IceStore@cdn/latest.zip` |
| Zip without jsDelivr (see "Limits") | `https://raw.githubusercontent.com/HSinghHira/IceStore/cdn/store.zip` |

The website addresses (`https://icestore.hsinghhira.me/store.json`,
`.../store.zip`) keep working as before.

## What is on the branch

Only build output, never source files:

```
store.json            store name and id (what you register in ZimaOS)
index.json            every app; its base_url is the jsDelivr address above
metadata.tar.gz       index, store and every app's compose/meta in one file
metadata.sha256       its checksum
store/digest_cache.txt
apps/<app id>/        docker-compose.yml, docker-compose.<arch>.yml,
                      meta.json, assets/ (icon, screenshots as WebP)
store.zip             the CasaOS-style store (Apps/ folders)
latest.zip            the same file under its old name
one/<folder>/         a store that holds only one app (one_app_stores.py):
                      store.json (store_id com.icestore.one.<folder>),
                      index.json (that app; base_url is one/<folder>, the
                      store's own folder), apps/<id>/ (a copy of the app's
                      files, same bytes as apps/<id>/), metadata.tar.gz and
                      .sha256, and store.zip (Apps/<folder>/ only)
bundles/<id>/         the same five files for each bundle in
                      site/bundles.json (store_id com.icestore.bundle.<id>,
                      the bundle's apps only)
```

Each app page on the website shows its one-app links under "Add only this app":
`https://cdn.jsdelivr.net/gh/HSinghHira/IceStore@cdn/one/<folder>/store.json`
for ZimaOS and `.../one/<folder>/store.zip` for CasaOS, ReCasaOS and Homeio.
Each bundle page shows the same two for its bundles/<id>/ store ("Add this
bundle as a store"). On CasaOS the zip link also works with
`sudo casaos-cli app-management register app-store <zip link>`. These files
are the same bytes from build to build until an app in them changes, so only
changed stores are purged on jsDelivr.

ZimaOS treats `index.json`'s `base_url` as the store's address and fetches
the store (its index and metadata bundle too) from there. That is why each
one-app and bundle store has its own folder as `base_url` and its own copy of
its apps' files: with the branch root as `base_url`, adding a one-app link
added every app in IceStore. Git keeps identical files once, so the copies
add almost nothing to the branch.

`index.json` lists each app's files as paths (`/apps/<id>/meta.json`) that
ZimaOS joins to `base_url`. That is why the branch has a copy of the store
built for the jsDelivr base URL, not a copy of the website's files. In the
website's copy every one of those addresses points at Cloudflare.
Each compose's `x-casaos.icon` points at jsDelivr too. Links in app
descriptions ("Visit: https://icestore.hsinghhira.me/app/<app>/") still
point at the website on purpose, because people open those in a browser.

## How it is published

`release-store.yml` runs on every push to `main` that changes the store, and
can be started by hand (`gh workflow run release-store.yml`).

1. `build` builds the website's store into `dist/` as before. It also runs
   the same builder a second time with
   `--base-url https://cdn.jsdelivr.net/gh/HSinghHira/IceStore@cdn`. This
   run reuses the image and WebP caches, so it makes no new registry
   lookups. It adds `store.zip` and `latest.zip` and checks the result with
   `.github/scripts/check_cdn_bundle.py`. The checker covers valid JSON,
   every listed file present, no fetched address on the website, and zips
   that open. The result is kept as the `cdn-store` artifact.
   These steps use `continue-on-error`, so a problem with the CDN copy never
   stops the website deploy.
2. `deploy` deploys the website to GitHub Pages, unchanged.
3. `publish-cdn` runs only when `check` (the app checker) and `build` both
   passed:
   - It stops with an error if the CDN copy was not built and checked. The
     branch is then left as it was, so a failed or partial build never
     reaches it.
   - It checks the bundle again.
   - It replaces the `cdn` branch with one new commit that has no parent
     (`.github/scripts/publish_cdn.sh`). Files a build no longer makes
     disappear, and the branch never piles up old 25 MB zips. The push uses
     `--force-with-lease`, and the workflow's concurrency group runs one
     release at a time.
   - It purges jsDelivr's cache for the entry files and every changed file,
     then downloads `store.json`, `index.json`, `metadata.sha256` and both
     zips from jsDelivr (and the zips from raw.githubusercontent.com) and
     compares them with what it published
     (`.github/scripts/cdn_refresh.py`). The results are a table in the
     run's summary. The job fails if jsDelivr still serves an old
     `store.json` or `index.json`.

There is no loop: a push made with the workflow's `GITHUB_TOKEN` starts no
workflow, and no workflow runs on pushes to `cdn`.

### Permissions

The workflow keeps `contents: read` (plus `pages` and `id-token` for
GitHub Pages). Only `publish-cdn` gets `contents: write`. The token is
passed to git as a masked header and never appears in a URL or the log.

Needs nothing set by hand, unless a branch ruleset or branch protection
covers all branches. In that case, allow `github-actions[bot]` to force-push
to `cdn`, or leave `cdn` out of the rule. Settings → Actions → General →
"Workflow permissions" may stay on "Read repository contents", because the
job asks for `contents: write` itself.

## Caching and limits

- jsDelivr keeps files from a branch for up to 12 hours (7 days in
  browsers). The purge after each publish makes a new store show up within
  minutes. If a purge fails, the file refreshes on its own within 12 hours.
  When more than 600 files change at once, only the entry files are purged.
- jsDelivr does not serve a file over 20 MB from GitHub. The zips are about
  25–30 MB, almost all app icons, so jsDelivr may refuse them. The run's
  summary shows whether it served them. If it doesn't,
  `https://raw.githubusercontent.com/HSinghHira/IceStore/cdn/store.zip`
  serves the same file from the same branch, also without Cloudflare.
  ZimaOS's `store.json` route is not affected.
- The `@cdn` address always means the newest build. No versioned addresses
  are needed, because the purge handles freshness.

## Troubleshooting

- **Publish a new build now:** `gh workflow run release-store.yml` (or
  Actions → "Build and publish app store" → Run workflow).
- **Purge one file by hand:** open
  `https://purge.jsdelivr.net/gh/HSinghHira/IceStore@cdn/store.json`.
- **See what is published:** the `cdn` branch on GitHub, or
  `https://data.jsdelivr.com/v1/packages/gh/HSinghHira/IceStore@cdn`.
- **`publish-cdn` failed at "Stop if the CDN copy was not built":** read the
  build job's "Build the CDN copy of the store" step. The website still
  deployed.
- **The push was rejected:** a branch rule blocks force-pushes to `cdn`
  (see Permissions), or another run published at the same moment. Run the
  workflow again.
- **Never edit the `cdn` branch by hand.** The next publish replaces it.
