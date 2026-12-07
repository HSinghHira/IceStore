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
// When the file lists at least one account it is the source of truth: every
// ACCOUNT_N_* variable from the app settings is replaced by the accounts on
// the page (email, password, authenticator key, recovery email, country,
// language and proxy). Without the file, the app settings are used as before.
//
// Settings saved on the page (config/.icestore-settings.json) become the
// matching CONFIG_* variables, which upstream applies over config.json when a
// run loads its config.
'use strict'
const fs = require('node:fs')

const CONF = '/usr/src/microsoft-rewards-script/config'
const FILE = `${CONF}/.icestore-accounts.json`
const SETTINGS_FILE = `${CONF}/.icestore-settings.json`

// Page setting -> upstream variable (see upstream's ConfigEnvOverrides).
const SETTING_ENV = {
    taskDelayMin: 'CONFIG_TASK_DELAY_MIN',
    taskDelayMax: 'CONFIG_TASK_DELAY_MAX',
    searchAttempts: 'CONFIG_SEARCH_ON_BING_MAX_ATTEMPTS',
    readToEarn: 'CONFIG_WORKER_READ_TO_EARN',
    accountLocale: 'CONFIG_SEARCH_USE_ACCOUNT_LOCALE',
    continueOnBotWarning: 'CONFIG_CONTINUE_ON_BOT_WARNING',
    apiReport: 'CONFIG_EXPERIMENTAL_BROWSER_SEARCH_API_REPORT'
}
const METHODS = ['auto', 'phone', 'sms', 'email']

// Sign-in choice per account (lowercase email -> method), read by login-bridge.cjs.
globalThis.__icestoreMethods = {}

try {
    const list = JSON.parse(fs.readFileSync(FILE, 'utf8')).accounts
    if (Array.isArray(list) && list.some(a => a && a.email)) {
        for (const name of Object.keys(process.env)) {
            if (/^ACCOUNT_\d+_/.test(name)) delete process.env[name]
        }
        list.filter(a => a && a.email).forEach((a, i) => {
            const set = (key, value) => {
                if (value != null && value !== '') process.env[`ACCOUNT_${i + 1}_${key}`] = String(value)
            }
            set('EMAIL', a.email)
            set('PASSWORD', a.password)
            set('TOTP_SECRET', a.totp)
            set('RECOVERY_EMAIL', a.recovery)
            set('GEO_LOCALE', a.geo || 'auto')
            set('LANG_CODE', a.lang || 'en')
            if (a.proxyUrl) {
                set('PROXY_URL', a.proxyUrl)
                set('PROXY_PORT', a.proxyPort)
                set('PROXY_USERNAME', a.proxyUser)
                set('PROXY_PASSWORD', a.proxyPass)
                set('PROXY_HTTP', 'true')
            }
            if (METHODS.includes(a.method)) globalThis.__icestoreMethods[String(a.email).toLowerCase()] = a.method
        })
    }
} catch {
    // No file yet, or unreadable: the app settings apply.
}

try {
    const saved = JSON.parse(fs.readFileSync(SETTINGS_FILE, 'utf8'))
    for (const [key, name] of Object.entries(SETTING_ENV)) {
        const v = saved[key]
        if (v !== undefined && v !== null && v !== '') process.env[name] = String(v)
    }
} catch {
    // Nothing saved on the page: config.json and the app settings apply.
}

// Codes and phone approvals answered on the dashboard page.
require('./login-bridge.cjs')
