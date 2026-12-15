#!/bin/sh
# Docker HEALTHCHECK for ente-mcp. Before the Ente login, nginx answering is
# enough (the app is waiting for the person, not broken). After it,
# /icestore-health goes through to mcp-proxy's /healthz with the token, so a
# stopped MCP server turns the container unhealthy.
exec wget -q -O /dev/null -T 5 "http://127.0.0.1:8080/icestore-health"
