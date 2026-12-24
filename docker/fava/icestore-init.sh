#!/bin/sh
# IceStore start script for Fava.
#   - BEANCOUNT_FILE blank or missing: /data/main.beancount, made with a few
#     starter lines on the first start.
#   - BEANCOUNT_FILE set: that file is used as it is (it may hold several
#     ledgers separated by spaces, as Fava allows).
set -eu

log() { echo "[icestore] $*"; }

[ -n "${BEANCOUNT_FILE:-}" ] || BEANCOUNT_FILE=/data/main.beancount
[ -n "${FAVA_HOST:-}" ] || FAVA_HOST=0.0.0.0
export BEANCOUNT_FILE FAVA_HOST

if [ "$BEANCOUNT_FILE" = /data/main.beancount ] && [ ! -e /data/main.beancount ]; then
  mkdir -p /data
  cat > /data/main.beancount <<'LEDGER'
; Your Beancount ledger. Edit it in Fava (Editor) or in the Files app at
; /DATA/AppData/fava/data/main.beancount.
option "title" "My ledger"
option "operating_currency" "USD"

2026-01-01 open Assets:Bank:Checking
2026-01-01 open Expenses:Food
2026-01-01 open Equity:Opening-Balances
LEDGER
  log "first start: made a starter ledger at /data/main.beancount"
fi

exec "$@"
