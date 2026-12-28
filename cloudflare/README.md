# icestore.app on Cloudflare

One Worker serves the website and builds custom bundle stores.

- **The website** is the site build (`dist/` from `release-store.yml`) as the
  Worker's static assets, without the app store copy (`apps/`, `store/`,
  `store.zip`, `latest.zip`). That keeps it near 12,500 files, under the
  20,000-file limit, and every file under 25 MiB.
- **Store files** that are not assets are passed through from the `cdn` branch:
  `/apps/...` and `/store/...` from jsDelivr, `/store.zip` and `/latest.zip`
  from raw.githubusercontent.com (they are over jsDelivr's 20 MB limit).
- **Custom bundles**: `/custom/<a,b,c>/` is a store holding only those apps
  (Apps/ folder names, any order, up to `MAX_APPS`):

  | File | For |
  |---|---|
  | `store.json` | ZimaOS: register this link |
  | `index.json` | the apps, `base_url` is this folder |
  | `metadata.tar.gz`, `metadata.sha256` | what ZimaOS downloads |
  | `store.zip` | CasaOS, ReCasaOS, Homeio |
  | `apps/<id>/...` | each app's compose, meta and icon, from jsDelivr |

  The Worker builds them from the one-app stores on the `cdn` branch
  (`one/<folder>/metadata.tar.gz` and `one/<folder>/store.zip`, made by
  `.github/scripts/one_app_stores.py`) and keeps each built file in
  Cloudflare's cache for `CACHE_SECONDS`. The list is sorted, so
  `immich,affine` and `affine,immich` are the same store
  (`store_id` `com.icestore.custom.<hash of the list>`).

The website's Saved apps page and `custom/?apps=a,b` show these links when
`custom_bundles` is `true` in `site/site.json`.

## Deploying

`release-store.yml`'s `deploy-cloudflare` job runs `wrangler deploy` here after
every site build. It needs two repository secrets, and skips without them:

- `CLOUDFLARE_ACCOUNT_ID`: the account that holds the icestore.app zone.
- `CLOUDFLARE_API_TOKEN`: a token with Account / Workers Scripts: Edit and,
  for the icestore.app zone, Zone / Workers Routes: Edit and DNS: Edit.

`wrangler.jsonc` attaches the Worker to `icestore.app` as a custom domain.
Cloudflare refuses that while the zone still has the GitHub Pages A records
for the apex, so those go first. To go back to GitHub Pages, remove the custom
domain and put the four A records (185.199.108.153 to 185.199.111.153) back.

## Testing

```sh
node --test cloudflare/test/*.test.mjs     # no network
cd cloudflare && npx wrangler@4 dev         # put a site build in cloudflare/site first
```
