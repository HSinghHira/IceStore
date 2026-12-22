#!/bin/sh
# Chromium for GPT to PDF's PDF renderer (CHROME_PATH points here).
# Chromium's own sandbox needs user namespaces, which Docker's default
# seccomp profile blocks. icestore-init tests that on start and sets
# GPTPDF_NO_SANDBOX=1 when it can't work, so PDFs still render.
if [ "${GPTPDF_NO_SANDBOX:-0}" = 1 ]; then
  exec /usr/bin/chromium --no-sandbox "$@"
fi
exec /usr/bin/chromium "$@"
