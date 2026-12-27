# IceStore for Portainer, Cosmos Cloud, Dockge, Komodo and Yacht

Made by `platforms/generate.py` from `Apps/` and replaced on every change.
**Do not edit these files**; change the app in `Apps/` instead. Full details
of every app: https://icestore.hsinghhira.me

| Platform | Apps | Add it |
|---|---|---|
| Portainer | 1153 apps | Settings → General → App Templates: `https://raw.githubusercontent.com/HSinghHira/IceStore/main/stores/portainer/templates.json` |
| Cosmos Cloud | 1141 apps | Market → Sources → Add: `https://raw.githubusercontent.com/HSinghHira/IceStore/main/stores/cosmos/index.json` |
| Yacht | 1020 apps | Templates → New Template → URL: `https://raw.githubusercontent.com/HSinghHira/IceStore/main/stores/yacht/templates.json` |
| Dockge | 1153 apps | Copy `stores/dockge/<app>/` into your stacks folder (below) |
| Komodo | 1153 apps | Add `stores/komodo/<app>.toml` as a Resource Sync (below) |

## Portainer

After adding the URL, open your environment → **Templates** → **Application**,
pick an app, check the fields (time zone, app data folder) and press
**Deploy the stack**. Portainer downloads this repository to read the app's
compose file, so the first deploy takes a while.

## Dockge

Dockge has no app store; it runs every folder in its stacks folder
(`/opt/stacks` by default). To add an app, for example ntfy:

```sh
mkdir -p /opt/stacks/ntfy && cd /opt/stacks/ntfy
curl -fsSLO https://raw.githubusercontent.com/HSinghHira/IceStore/main/stores/dockge/ntfy/compose.yaml
curl -fsSL -o .env https://raw.githubusercontent.com/HSinghHira/IceStore/main/stores/dockge/ntfy/.env
```

Then open Dockge, check the `.env` values and press **Deploy**. Or paste both
files into **+ Compose**.

## Komodo

Each app is a Stack with its compose file inside the TOML. In Komodo open
**Syncs → New Resource Sync**, choose **Git Repo**, repo
`HSinghHira/IceStore`, branch `main`, resource path `stores/komodo/ntfy.toml`
(one line per app you want). Or choose **UI Defined** and paste the file.
Put the name of your Komodo server in `server` before you execute the sync.

## Folders

App data goes where each platform keeps it: `{DefaultDataPath}/<name>` on
Cosmos, `!config/<app>` on Yacht, `./data` beside the stack on Dockge and
Komodo, and `/DATA/AppData/<app>` on Portainer (a field in the deploy form; the
same folders as ZimaOS, which keeps its system drive read-only). Shared
folders (media, downloads) are `/srv/...` or the platform's own.
