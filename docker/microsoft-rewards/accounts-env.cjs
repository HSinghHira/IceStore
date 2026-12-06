// IceStore: accounts added on the dashboard, handed to the bot.
//
// Required at the very top of the bot's entry, dist/index.js (the Dockerfile
// adds the line), so every run gets it: Run now on the page, the daily cron
// run and cluster workers. (NODE_OPTIONS was tried first, but an app updated
// in ZimaOS can keep the old image's NODE_OPTIONS and lose the preload.)
// Upstream reads accounts only from ACCOUNT_N_* variables, when
// a run starts; this fills those variables from the file the dashboard
// writes (config/.icestore-accounts.json), so an account added or changed on
// the dashboard is used from the next run, with no restart.
//
// When the file lists at least one account it is the source of truth for
// sign-in: every ACCOUNT_N_EMAIL / _PASSWORD / _TOTP_SECRET / _RECOVERY_EMAIL
// from the app settings is replaced. Other per-slot settings (GEO_LOCALE,
// LANG_CODE, PROXY_*) are kept and still apply by slot number. Without the
// file, the app settings are used as before.
'use strict'
const fs = require('node:fs')

const FILE = '/usr/src/microsoft-rewards-script/config/.icestore-accounts.json'
const KEYS = ['EMAIL', 'PASSWORD', 'TOTP_SECRET', 'RECOVERY_EMAIL']
const METHODS = ['auto', 'phone', 'sms', 'email']

// Sign-in choice per account (lowercase email -> method), read by login-bridge.cjs.
globalThis.__icestoreMethods = {}

try {
    const list = JSON.parse(fs.readFileSync(FILE, 'utf8')).accounts
    if (Array.isArray(list) && list.some(a => a && a.email)) {
        for (const name of Object.keys(process.env)) {
            const m = /^ACCOUNT_\d+_(.+)$/.exec(name)
            if (m && KEYS.includes(m[1])) delete process.env[name]
        }
        list.filter(a => a && a.email).forEach((a, i) => {
            const set = (key, value) => {
                if (value != null && value !== '') process.env[`ACCOUNT_${i + 1}_${key}`] = String(value)
            }
            set('EMAIL', a.email)
            set('PASSWORD', a.password)
            set('TOTP_SECRET', a.totp)
            set('RECOVERY_EMAIL', a.recovery)
            if (METHODS.includes(a.method)) globalThis.__icestoreMethods[String(a.email).toLowerCase()] = a.method
        })
    }
} catch {
    // No file yet, or unreadable: the app settings apply.
}

// Codes and phone approvals answered on the dashboard page.
require('./login-bridge.cjs')
