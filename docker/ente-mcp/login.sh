#!/bin/sh
# The login page (ttyd on /login/) runs this. It runs `ente-mcp login` and
# keeps the page open afterwards, so the result stays on screen and a typo
# can be fixed without reloading. The start script notices the new secrets
# file and starts the MCP server by itself.
while :; do
  printf '\n  Log in to Ente for Ente MCP\n'
  [ -n "${ENTE_API:-}" ] ||
    printf '  This logs in to Ente cloud. Self-hosted? Set ENTE_API in the app settings first.\n'
  printf '\n'
  if /usr/local/bin/ente-mcp login; then
    printf '\n  Done. The MCP server starts in a few seconds; you can close this page.\n'
    printf '  Press Enter to log in again.\n'
  else
    printf '\n  Login failed (see the message above). Press Enter to try again.\n'
  fi
  read -r _ || exit 0
done
