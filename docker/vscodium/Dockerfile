# syntax=docker/dockerfile:1.7
#
# linuxserver's VSCodium web image, as upstream ships it, plus:
#   - one IceStore start script that gives every install its own connection
#     token (made on first start, kept in /config);
#   - a webview fix (below).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lscr.io/linuxserver/vscodium-web:1.143.17232-ls50

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

# Webview fix. VSCodium's product config points webviews at Microsoft's CDN
# for an old insider build (https://{{uuid}}.vscode-cdn.net/insider/ef65ac1b…),
# whose webview service worker is an older version than this workbench
# expects, so every webview (Claude Code, Roo Code, Markdown preview…) stays
# blank. Load them from the server's own matching copy instead, at
# <page dir>/{{quality}}-{{commit}}/static/…/pre/ (same origin, like
# code-server). Computed in the browser so any domain or base path works.
# If a later upstream drops the hard-coded template the build only warns.
RUN set -eu; \
    files=$(grep -rl 'webviewContentExternalBaseUrlTemplate:"https://{{uuid}}.vscode-cdn.net/' /app/vscodium-web/out || true); \
    if [ -z "$files" ]; then \
      echo "WARN: webview template not found, webview fix skipped"; \
    else \
      for f in $files; do \
        sed -i 's|webviewContentExternalBaseUrlTemplate:"https://{{uuid}}.vscode-cdn.net/[^"]*"|webviewContentExternalBaseUrlTemplate:(typeof document<"u"?document.baseURI.replace(/[?#].*$/,"").replace(/[^/]*$/,""):"/")+"{{quality}}-{{commit}}/static/out/vs/workbench/contrib/webview/browser/pre/"|' "$f"; \
        grep -q '"{{quality}}-{{commit}}/static/out/vs/workbench/contrib/webview/browser/pre/"' "$f"; \
        echo "patched webview endpoint in $f"; \
      done; \
    fi

LABEL org.opencontainers.image.title="vscodium" \
      org.opencontainers.image.description="VSCodium web with a per-install connection token" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

# The script ends with `exec /init`, so s6-overlay still runs as PID 1.
ENTRYPOINT ["/usr/local/bin/icestore-init"]
