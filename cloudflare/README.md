# icestore.app on Cloudflare

icestore.app's DNS records point at GitHub Pages and go through Cloudflare's
proxy (SSL mode Full). The website and the full store are still served by
GitHub Pages. One Worker, `icestore`, runs on the route
`icestore.app/custom/*` and builds custom bundle stores:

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

The Worker is deployed as it is in this folder (`npx wrangler@4 deploy`, or the
`deploy-cloudflare` job in `release-store.yml` once the `CLOUDFLARE_API_TOKEN`
and `CLOUDFLARE_ACCOUNT_ID` secrets exist). Without a route match nothing
changes: GitHub Pages answers every other address.

`src/index.js` can also serve the site itself as static assets (the
`cf-site` artifact the build makes, apps/ and the zips passed through from the
cdn branch), if the site ever moves off GitHub Pages: add an `assets` block
(`directory: ./site`, `binding: ASSETS`) to `wrangler.jsonc`.

To turn custom bundles off, delete the route in the Cloudflare dashboard (or
set the DNS records back to DNS only) and set `custom_bundles` to `false` in
`site/site.json`.

## Testing

```sh
node --test cloudflare/test/*.test.mjs     # no network
cd cloudflare && npx wrangler@4 dev         # put a site build in cloudflare/site first
```
