---
site: https://github.com/anandhakrishnanaji/ente-mcp
source: https://github.com/anandhakrishnanaji/ente-mcp
keywords: [mcp, ai, photos, ente]
screenshots: [Searching a trip and viewing thumbnails, Downloading an original]
services:
  - { name: Status page, path: /, icon: info }
  - { name: Log in to Ente, path: /login/, icon: check }
  - { name: MCP (streamable HTTP), path: /mcp, icon: plug }
  - { name: MCP (SSE), path: /sse, icon: plug }
variables:
  - name: ENTE_MCP_AUTH_TOKEN
    group: Access
    default: ""
    description: >-
      The token your AI app sends as "Authorization: Bearer <token>".
      Blank means one made on first start and shown in the CREDENTIALS box. Set "off" for no token
      at all; then anyone who can reach the port can read your photos.
  - name: ENTE_MCP_ALBUMS
    group: Albums
    default: ""
    description: >-
      Show only these albums: a comma-separated list of album names or ids
      (case does not matter). Blank means every album.
  - name: ENTE_MCP_EXCLUDE_ALBUMS
    group: Albums
    default: ""
    description: >-
      Albums that are never shown or decrypted, like "Documents,IDs".
  - name: ENTE_MCP_INCLUDE_HIDDEN
    group: Albums
    default: ""
    description: >-
      Set to 1 to also show Ente's hidden albums. They are left out by
      default.
  - name: ENTE_MCP_DOWNLOAD_DIR
    group: Downloads
    default: /downloads
    description: >-
      The folder inside the app where ente_download_file saves originals
      when the AI doesn't name one. /downloads is the app's downloads
      folder on ZimaOS.
---

# Ente MCP

Ente MCP is a read-only [MCP](https://modelcontextprotocol.io) server for [Ente Photos](https://ente.com). Your AI app (Claude Code, LM Studio, Open WebUI, n8n or any MCP client) can list albums, search by name, date or place, look at thumbnails and download originals. It works with Ente's cloud and with self-hosted Ente, such as the Ente apps in IceStore.

Ente is end-to-end encrypted, so this app logs in as a full Ente client and decrypts on your server. Upstream only talks MCP over stdio on the same machine. This app adds [mcp-proxy](https://github.com/sparfenyuk/mcp-proxy) so other devices reach it over HTTP, a login page in the browser, and an access token.

ente-mcp is unofficial and not made by Ente.

## Features

- Browse albums, list files by album and date, and see library stats
- Search by file name, caption, album, date range or GPS radius
- Thumbnails the AI can see, and full originals saved to a downloads folder
- No write or delete tools: it can't change your library
- Limit it to some albums with `ENTE_MCP_ALBUMS` or `ENTE_MCP_EXCLUDE_ALBUMS`
- Streamable HTTP (`/mcp`) and SSE (`/sse`), protected by a token

## How to use

1. Open Ente MCP and click **Log in to Ente**. Sign in with your Ente email, password and code.
2. Copy the TOKEN from the app's logs, in the box marked CREDENTIALS.
3. In your AI app, add the MCP server `http://[ZIMAOS-IP-ADDRESS]:7278/mcp` with the header `Authorization: Bearer <TOKEN>`.
4. Ask it: *"Use ente_status, then show me my albums."*

Claude Code, for example:

```sh
claude mcp add --transport http ente http://[ZIMAOS-IP-ADDRESS]:7278/mcp --header "Authorization: Bearer <TOKEN>"
```

Apps that only know SSE use `http://[ZIMAOS-IP-ADDRESS]:7278/sse` with the same header.

## Before you install

**Use a separate Ente account if you can.** The app keeps the master key of the account it logs in with, and that key opens every photo the account can see. Make a second Ente account, share only the albums the AI may see with it from your main account, and log in with that one. With your main account, use `ENTE_MCP_ALBUMS` or `ENTE_MCP_EXCLUDE_ALBUMS` to limit what the AI sees.

**Self-hosted Ente:** set `ENTE_API` to your museum (API) address, like `http://192.168.1.20:6601`, before you log in. Leave it empty for Ente's own cloud.

**Logging in.** After install, open `http://[ZIMAOS-IP-ADDRESS]:7278` and click **Log in to Ente** (or open `/login/`). A terminal opens in your browser and runs `ente-mcp login`: type your email and password, then the code Ente emails you, your two-factor code, or follow the passkey link and press Enter. If it fails, press Enter to try again. The login page has no password of its own: it can only sign the app in, never show an account, so keep the port on your home network. You can also run `docker exec -it ente-mcp ente-mcp login` from a terminal on the server. The MCP server starts by itself a few seconds after "Logged in", and restarts by itself after a new login. The first sync of a large library can take a while; other tools wait for it.

**Where things are kept.** Containers have no keyring, so the login is sealed under a device key file instead: the login in `/DATA/AppData/ente-mcp/data/config/ente-mcp/secrets.json`, its key in `/DATA/AppData/ente-mcp/data/device-key/device.key`. Together they open your account: keep that folder private and out of shared backups. Downloads go to `/DATA/AppData/ente-mcp/downloads`.

**Keep the port on your home network.** Anyone with the token can read every photo the account can see.

**If tools say AUTH_FAILED,** the Ente session ended: log in again on the login page. To log out for good, end the session in any Ente app under Settings, Security, Active sessions, then delete the `data` folder.

More settings (albums, hidden albums, the token) are in the Variables tab. Add them in the app settings in your dashboard.
