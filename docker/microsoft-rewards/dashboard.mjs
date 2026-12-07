// IceStore dashboard for Microsoft-Rewards-Script.
//
// A small web page on port 8080 (published as 7145) so people never deal with
// the Control API or its token. One password, then six steps on one page:
//
//   1. Microsoft accounts: add, edit (saved details filled in), remove; per
//      account the sign-in way, country, language and proxy.
//   2. Sign in: per account, the steps of its sign-in as they happen (from
//      login-bridge.cjs, which writes /run/icestore/signin/*.json), with the
//      code / phone digits / email / Authenticator number asked right there.
//   3. Points and runs.
//   4. Settings: daily time (through the Control API's schedule), time zone,
//      run on start, page password and the CONFIG_* options
//      (config/.icestore-settings.json, applied to each run by accounts-env.cjs).
//   5. Notifications with Apprise (installed in the image): URLs and events,
//      sent by the watcher at the bottom of this file.
//   6. Log, with Copy and Clear.
//
// The page talks to this server; this server talks to the Control API on
// 127.0.0.1:3010 with the token, which never leaves the container.
//
// Env (set by icestore-init): DASHBOARD_PASSWORD, DASHBOARD_PASSWORD_FILE,
// DASHBOARD_PASSWORD_FROM_ENV, API_TOKEN, API_PORT, DASHBOARD_PORT (8080).
import http from 'node:http'
import crypto from 'node:crypto'
import fs from 'node:fs'
import { execFile } from 'node:child_process'

const PORT = Number(process.env.DASHBOARD_PORT || 8080)
const API = `http://127.0.0.1:${process.env.API_PORT || 3010}`
const TOKEN = process.env.API_TOKEN || ''
let PASSWORD = process.env.DASHBOARD_PASSWORD || ''
const PASSWORD_FILE = process.env.DASHBOARD_PASSWORD_FILE || ''
const PASSWORD_FROM_ENV = process.env.DASHBOARD_PASSWORD_FROM_ENV === '1'
const CONF = process.env.ICESTORE_CONF_DIR || '/usr/src/microsoft-rewards-script/config'
// Every app on one ZimaOS shares the host, and browsers share cookies across
// ports, so the cookie name is this app's own.
const COOKIE = 'icestore_msrewards'
const sessions = new Map() // id -> expiry (ms)
const DAY = 24 * 3600 * 1000

if (!PASSWORD) {
    console.error('[dashboard] DASHBOARD_PASSWORD is empty; refusing to start')
    process.exit(1)
}

const READS = new Set(['/status', '/points', '/history', '/logs', '/accounts', '/schedule', '/health'])
const WRITES = new Set(['/start', '/stop'])

function same(a, b) {
    const x = crypto.createHash('sha256').update(String(a)).digest()
    const y = crypto.createHash('sha256').update(String(b)).digest()
    return crypto.timingSafeEqual(x, y)
}

function signedIn(req) {
    const m = (req.headers.cookie || '').match(new RegExp(`(?:^|;\\s*)${COOKIE}=([a-f0-9]{64})`))
    if (!m) return false
    const exp = sessions.get(m[1])
    if (!exp || exp < Date.now()) {
        sessions.delete(m[1])
        return false
    }
    return true
}

function send(res, code, type, body, headers = {}) {
    res.writeHead(code, {
        'Content-Type': type,
        'Cache-Control': 'no-store',
        'X-Content-Type-Options': 'nosniff',
        'X-Frame-Options': 'SAMEORIGIN',
        ...headers
    })
    res.end(body)
}
const json = (res, code, data) => send(res, code, 'application/json', JSON.stringify(data))

function readBody(req, limit = 4096) {
    return new Promise((resolve, reject) => {
        let data = ''
        req.on('data', c => {
            data += c
            if (data.length > limit) {
                reject(new Error('too large'))
                req.destroy()
            }
        })
        req.on('end', () => resolve(data))
        req.on('error', reject)
    })
}

async function callApi(method, path, search = '', body) {
    const hasBody = method !== 'GET'
    const r = await fetch(API + path + search, {
        method,
        headers: {
            ...(TOKEN ? { Authorization: `Bearer ${TOKEN}` } : {}),
            ...(hasBody ? { 'Content-Type': 'application/json' } : {})
        },
        body: hasBody ? JSON.stringify(body || {}) : undefined,
        signal: AbortSignal.timeout(10000)
    })
    return { status: r.status, text: await r.text() }
}

async function apiJson(method, path, search = '', body) {
    const r = await callApi(method, path, search, body)
    let data = {}
    try {
        data = JSON.parse(r.text)
    } catch {}
    if (r.status >= 400) throw new Error(data.error || data.message || `Control API error ${r.status}`)
    return data
}

function writeSecret(file, text) {
    const tmp = `${file}.tmp`
    fs.writeFileSync(tmp, text, { mode: 0o600 })
    fs.renameSync(tmp, file)
}
function readJsonFile(file, fallback) {
    try {
        return JSON.parse(fs.readFileSync(file, 'utf8'))
    } catch {
        return fallback
    }
}

// ---- Microsoft accounts, typed in on the page --------------------------
// Kept in config/.icestore-accounts.json (root only, 0600) and handed to the
// bot by accounts-env.cjs at the start of every run. Passwords, authenticator
// keys and proxy passwords are never sent back to the browser: the page only
// learns whether they are set. A blank one on edit keeps the saved one.
const ACCOUNTS_FILE = process.env.ICESTORE_ACCOUNTS_FILE || `${CONF}/.icestore-accounts.json`
const METHODS = ['auto', 'phone', 'sms', 'email']

function loadAccounts() {
    const list = readJsonFile(ACCOUNTS_FILE, {}).accounts
    return Array.isArray(list) ? list.filter(a => a && a.email) : []
}
const saveAccounts = list => writeSecret(ACCOUNTS_FILE, JSON.stringify({ accounts: list }, null, 2) + '\n')

// Accounts set the old way, in the app settings (shown when the page has none).
function settingsAccounts() {
    return Object.keys(process.env)
        .map(k => /^ACCOUNT_(\d+)_EMAIL$/.exec(k))
        .filter(Boolean)
        .map(m => process.env[m[0]])
        .filter(e => e && e !== 'CHANGEME')
}

const cleanTotp = v => String(v || '').replace(/\s+/g, '').toUpperCase()
const isEmail = v => /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(v)

async function accountsRoute(req, res, path) {
    const list = loadAccounts()
    const view = () =>
        json(res, 200, {
            accounts: loadAccounts().map(a => ({
                email: a.email,
                method: a.method || 'auto',
                hasPassword: !!a.password,
                hasTotp: !!a.totp,
                recovery: a.recovery || '',
                geo: a.geo || 'auto',
                lang: a.lang || 'en',
                proxyUrl: a.proxyUrl || '',
                proxyPort: a.proxyPort || '',
                proxyUser: a.proxyUser || '',
                hasProxyPass: !!a.proxyPass
            })),
            fromSettings: settingsAccounts()
        })

    if (req.method === 'GET' && path === '/app/accounts') return view()

    const m = /^\/app\/accounts\/(\d+)$/.exec(path)
    if (req.method === 'DELETE' && m) {
        const i = Number(m[1])
        if (!list[i]) throw new Error('That account is not there any more. Reload the page.')
        list.splice(i, 1)
        saveAccounts(list)
        return view()
    }

    if (req.method === 'POST' && (path === '/app/accounts' || m)) {
        const body = JSON.parse((await readBody(req, 8192)) || '{}')
        const email = String(body.email || '').trim()
        if (!isEmail(email)) throw new Error('Type the email of your Microsoft account.')
        const totp = cleanTotp(body.totp)
        if (totp && !/^[A-Z2-7]+=*$/.test(totp))
            throw new Error('The authenticator key has only letters A-Z and numbers 2-7. Copy it again from your Microsoft account.')
        const recovery = String(body.recovery || '').trim()
        if (recovery && !isEmail(recovery)) throw new Error('The recovery email does not look right.')
        const geo = String(body.geo || 'auto').trim()
        if (!/^(auto|[A-Za-z]{2})$/.test(geo)) throw new Error('Country is auto, or two letters like NZ or US.')
        const lang = String(body.lang || 'en').trim()
        if (!/^[A-Za-z]{2,3}(-[A-Za-z0-9]{2,8})*$/.test(lang)) throw new Error('Language looks like en, nl or pt-BR.')
        const proxyUrl = String(body.proxyUrl || '').trim()
        if (proxyUrl && !/^(https?|socks[45]):\/\/[^\s]+$/i.test(proxyUrl))
            throw new Error('The proxy address starts with http://, https://, socks4:// or socks5://.')
        const proxyPort = String(body.proxyPort || '').trim()
        if (proxyUrl && !/^\d{1,5}$/.test(proxyPort)) throw new Error('Type the proxy port, a number like 8080.')
        const method = METHODS.includes(body.method) ? body.method : 'auto'
        const i = m ? Number(m[1]) : -1
        if (m && !list[i]) throw new Error('That account is not there any more. Reload the page.')
        if (list.some((a, j) => j !== i && a.email.toLowerCase() === email.toLowerCase()))
            throw new Error('That account is already on the list.')
        const old = m ? list[i] : {}
        const next = {
            email,
            password: body.password ? String(body.password) : old.password || '',
            totp: totp || old.totp || '',
            recovery,
            method,
            geo: geo === 'auto' ? 'auto' : geo.toUpperCase(),
            lang,
            proxyUrl,
            proxyPort: proxyUrl ? proxyPort : '',
            proxyUser: proxyUrl ? String(body.proxyUser || '').trim() : '',
            proxyPass: proxyUrl ? (body.proxyPass ? String(body.proxyPass) : old.proxyPass || '') : ''
        }
        if (m) list[i] = next
        else list.push(next)
        saveAccounts(list)
        return view()
    }

    return json(res, 404, { error: 'not found' })
}

// ---- Questions from the bot while it signs in (login-bridge.cjs) ---------
// The bot writes <id>.json (a code to type, an email or phone digits to
// confirm) and approve.json (the Microsoft Authenticator number) to
// PROMPT_DIR and waits; the page shows them and writes <id>.answer.
const PROMPT_DIR = process.env.ICESTORE_PROMPT_DIR || '/run/icestore/prompts'
const SIGNIN_DIR = process.env.ICESTORE_SIGNIN_DIR || '/run/icestore/signin'

function readDir(dir) {
    try {
        return fs.readdirSync(dir).filter(n => n.endsWith('.json')).map(n => readJsonFile(`${dir}/${n}`, null)).filter(Boolean)
    } catch {
        return []
    }
}

function openPrompts() {
    const now = Date.now()
    return readDir(PROMPT_DIR)
        .filter(p => p.expiresAt > now)
        .sort((a, b) => a.createdAt - b.createdAt)
        .map(p => ({ ...p, secondsLeft: Math.max(0, Math.round((p.expiresAt - now) / 1000)) }))
}

async function promptsRoute(req, res, path) {
    if (req.method === 'GET' && path === '/app/prompts') return json(res, 200, { prompts: openPrompts() })
    const m = /^\/app\/prompts\/([a-f0-9]{16})$/.exec(path)
    if (req.method === 'POST' && m) {
        if (!openPrompts().some(p => p.id === m[1])) throw new Error('That question has expired. Press Run now to try again.')
        const answer = String(JSON.parse((await readBody(req)) || '{}').answer || '').trim()
        if (!answer || answer.length > 200) throw new Error('Type the answer first.')
        writeSecret(`${PROMPT_DIR}/${m[1]}.answer`, answer)
        return json(res, 200, { ok: true })
    }
    return json(res, 404, { error: 'not found' })
}

// ---- Settings (step 4) ---------------------------------------------------
const SETTINGS_FILE = `${CONF}/.icestore-settings.json`
const DURATION = /^\d+(\.\d+)?\s*(ms|msecs?|milliseconds?|s|secs?|seconds?|m|mins?|minutes?|h|hrs?|hours?)$/i
const BOOL_KEYS = ['readToEarn', 'accountLocale', 'continueOnBotWarning', 'apiReport']

async function settingsRoute(req, res) {
    const saved = readJsonFile(SETTINGS_FILE, {})
    if (req.method === 'GET') {
        let cfg = {}
        let schedule = {}
        try {
            const c = await apiJson('GET', '/config')
            cfg = c.config || c.data || c
        } catch {}
        try {
            const s = await apiJson('GET', '/schedule')
            schedule = s.schedule || s
        } catch {}
        const pick = (key, fromConfig, fallback) => (saved[key] !== undefined ? saved[key] : fromConfig !== undefined ? fromConfig : fallback)
        return json(res, 200, {
            settings: {
                tz: saved.tz || process.env.TZ || 'UTC',
                runOnStart: saved.runOnStart !== undefined ? saved.runOnStart : process.env.RUN_ON_START === 'true',
                taskDelayMin: pick('taskDelayMin', cfg.taskDelay && cfg.taskDelay.min, '15sec'),
                taskDelayMax: pick('taskDelayMax', cfg.taskDelay && cfg.taskDelay.max, '30sec'),
                searchAttempts: pick('searchAttempts', cfg.searchSettings && cfg.searchSettings.maxSearchOnBingAttempts, 3),
                readToEarn: pick('readToEarn', cfg.workers && cfg.workers.doReadToEarn, true),
                accountLocale: pick('accountLocale', cfg.searchSettings && cfg.searchSettings.useAccountLocale, true),
                continueOnBotWarning: pick('continueOnBotWarning', cfg.continueOnBotWarning, false),
                apiReport: pick('apiReport', cfg.experimental && cfg.experimental.browserSearchApiReport, false)
            },
            cron: schedule.cron || process.env.CRON_SCHEDULE || '',
            timezoneNow: process.env.TZ || 'UTC',
            passwordFromEnv: PASSWORD_FROM_ENV
        })
    }

    const body = JSON.parse((await readBody(req, 8192)) || '{}')
    const next = { ...saved }
    const tz = String(body.tz || '').trim()
    if (tz) {
        if (!/^[A-Za-z0-9_+\-/]+$/.test(tz) || tz.includes('..') || !fs.existsSync(`/usr/share/zoneinfo/${tz}`))
            throw new Error('Unknown time zone. Use a name like Pacific/Auckland or Europe/London.')
        next.tz = tz
    }
    next.runOnStart = !!body.runOnStart
    for (const key of ['taskDelayMin', 'taskDelayMax']) {
        const v = String(body[key] || '').trim()
        if (!DURATION.test(v)) throw new Error('Waits look like 15sec, 30sec or 1min.')
        next[key] = v.replace(/\s+/g, '')
    }
    const attempts = Number(body.searchAttempts)
    if (!Number.isInteger(attempts) || attempts < 1 || attempts > 10) throw new Error('Tries for Search on Bing is a number from 1 to 10.')
    next.searchAttempts = attempts
    for (const key of BOOL_KEYS) next[key] = !!body[key]

    // The daily time goes to upstream's schedule (config/schedule.json + cron).
    let cron = ''
    const t = /^(\d{1,2}):(\d{2})$/.exec(String(body.time || ''))
    if (t && Number(t[1]) < 24 && Number(t[2]) < 60) cron = `${Number(t[2])} ${Number(t[1])} * * *`
    else if (body.cron) cron = String(body.cron).trim()
    if (cron) {
        let current = ''
        try {
            const s = await apiJson('GET', '/schedule')
            current = (s.schedule || s).cron || ''
        } catch {}
        if (cron !== current) await apiJson('PATCH', '/schedule', '', { cron, enabled: true })
    }

    if (body.password) {
        if (PASSWORD_FROM_ENV) throw new Error('The page password is set in the app settings (DASHBOARD_PASSWORD). Change it there.')
        const pw = String(body.password)
        if (pw.length < 8) throw new Error('Use at least 8 characters for the page password.')
        if (PASSWORD_FILE) writeSecret(PASSWORD_FILE, pw)
        PASSWORD = pw
    }

    writeSecret(SETTINGS_FILE, JSON.stringify(next, null, 2) + '\n')
    const tzChanged = !!tz && tz !== (process.env.TZ || 'UTC')
    return json(res, 200, { ok: true, restartForTimezone: tzChanged })
}

// ---- Notifications with Apprise (step 5) -----------------------------------
const NOTIFY_FILE = `${CONF}/.icestore-notify.json`
const APPRISE = process.env.APPRISE_BIN || '/usr/local/bin/apprise'
const EVENTS = { needs: true, done: true, failed: true, warn: true }
const isAppriseUrl = u => /^[a-z][a-z0-9+.-]*:\/\/\S+$/i.test(u)

function loadNotify() {
    const n = readJsonFile(NOTIFY_FILE, {})
    return {
        urls: Array.isArray(n.urls) ? n.urls.filter(u => typeof u === 'string' && isAppriseUrl(u)) : [],
        events: { ...EVENTS, ...(n.events || {}) }
    }
}

function apprise(urls, title, body) {
    return new Promise(resolve => {
        if (!urls.length) return resolve({ ok: false, detail: 'No Apprise URLs saved.' })
        execFile(APPRISE, ['-i', 'text', '-t', title, '-b', body, '--', ...urls], { timeout: 60000 }, (err, stdout, stderr) => {
            const out = String(stderr || stdout || (err && err.message) || '').trim().split('\n').slice(-3).join(' ')
            console.log(`[dashboard] notification "${title}": ${err ? `not sent (${out.slice(0, 200)})` : 'sent'}`)
            resolve({ ok: !err, detail: out.slice(0, 300) })
        })
    })
}

async function notifyRoute(req, res, path) {
    if (req.method === 'GET' && path === '/app/notify') return json(res, 200, loadNotify())
    const body = JSON.parse((await readBody(req, 16384)) || '{}')
    const urls = String(body.urls || '').split(/\r?\n/).map(u => u.trim()).filter(Boolean)
    const bad = urls.find(u => !isAppriseUrl(u))
    if (bad) throw new Error(`This line is not an Apprise URL: ${bad.slice(0, 60)}`)
    if (path === '/app/notify/test') {
        const r = await apprise(urls, 'Microsoft Rewards', `Test message from the Microsoft Rewards app on ${pageUrl()}.`)
        if (!r.ok) throw new Error(`Apprise could not send it. ${r.detail}`)
        return json(res, 200, { ok: true })
    }
    const events = {}
    for (const k of Object.keys(EVENTS)) events[k] = !!(body.events && body.events[k])
    writeSecret(NOTIFY_FILE, JSON.stringify({ urls, events }, null, 2) + '\n')
    return json(res, 200, loadNotify())
}

// The page's address, for links in messages: the last one a browser used.
let lastHost = ''
const pageUrl = () => (lastHost ? `http://${lastHost}` : 'the app page')

const WHAT = {
    approve: p => `approve the sign-in in Microsoft Authenticator${p.number ? ` (tap ${p.number})` : ''}`,
    code: () => 'type the code Microsoft sent',
    'email-address': () => 'type the full email address Microsoft hints at',
    'phone-digits': () => 'type the last 4 digits of your phone number'
}

// Watches for questions and finished runs, and sends the messages people
// asked for. One "needs you" message per account and kind of question per
// run (upstream asks again every 3 minutes; one message is enough).
const asked = new Set()
let wasRunning = null
let watching = false
async function watch() {
    if (watching) return
    watching = true
    try {
        const n = loadNotify()
        let running = null
        try {
            const s = await apiJson('GET', '/status')
            running = s.running !== undefined ? !!s.running : !!(s.state && s.state !== 'idle')
        } catch {}
        if (running && !wasRunning) asked.clear()
        if (n.urls.length && n.events.needs) {
            for (const p of openPrompts()) {
                const key = `${p.account || ''}|${p.kind}`
                if (asked.has(key)) continue
                asked.add(key)
                const what = (WHAT[p.kind] || (() => 'answer a question'))(p)
                const where = p.device === 'mobile' ? ' (phone browser sign-in)' : ''
                await apprise(n.urls, 'Microsoft Rewards needs you',
                    `${p.account || 'Your account'}${where}: ${what}. Open ${pageUrl()} within ${Math.max(1, Math.round(p.secondsLeft / 60))} minutes.`)
            }
        }
        if (n.urls.length && wasRunning && running === false) await runFinished(n)
        if (running !== null) wasRunning = running
    } finally {
        watching = false
    }
}

async function runFinished(n) {
    let run
    try {
        run = ((await apiJson('GET', '/history', '?limit=1')).runs || [])[0]
    } catch {
        return
    }
    if (!run) return
    const accounts = run.accounts || []
    const warned = accounts.filter(a => /bot.?score|bot activity|bot warning/i.test(String(a.error || '')))
    if (warned.length && n.events.warn)
        await apprise(n.urls, 'Microsoft Rewards: bot warning',
            `Microsoft warned about bot activity on ${warned.map(a => a.email).join(', ')}. The bot stopped for ${warned.length > 1 ? 'those accounts' : 'that account'}.`)
    const lines = accounts.map(a =>
        a.success === false
            ? `${a.email}: ${String(a.error || 'problem').slice(0, 140)}`
            : `${a.email}: ${a.collected != null ? `+${a.collected}` : 'done'}${a.currentBalance != null ? ` (balance ${a.currentBalance})` : ''}`)
    if (run.status === 'completed') {
        if (n.events.done)
            await apprise(n.urls, `Microsoft Rewards: ${run.collected != null ? `+${run.collected} points` : 'run finished'}`, lines.join('\n') || 'Run finished.')
    } else if (n.events.failed) {
        await apprise(n.urls, `Microsoft Rewards: run ${run.status || 'stopped'}`, `${lines.join('\n') || 'The run did not finish.'}\n${pageUrl()}`)
    }
}
setInterval(() => watch().catch(() => {}), 5000).unref()

// ---- HTTP ------------------------------------------------------------------
async function guarded(req, res, fn) {
    if (req.method !== 'GET' && req.headers['x-requested-with'] !== 'dashboard') return json(res, 403, { error: 'forbidden' })
    try {
        return await fn()
    } catch (e) {
        return json(res, 400, { error: e.message })
    }
}

let failures = 0
const server = http.createServer(async (req, res) => {
    const url = new URL(req.url, 'http://x')
    const path = url.pathname

    if (path === '/healthz') return send(res, 200, 'text/plain', 'ok')

    if (path === '/login' && req.method === 'POST') {
        let pw = ''
        try {
            pw = new URLSearchParams(await readBody(req)).get('password') || ''
        } catch {
            return send(res, 413, 'text/plain', 'too large')
        }
        if (failures > 20) await new Promise(r => setTimeout(r, 2000))
        if (!same(pw, PASSWORD)) {
            failures++
            return send(res, 303, 'text/plain', '', { Location: '/?wrong=1' })
        }
        failures = 0
        const id = crypto.randomBytes(32).toString('hex')
        sessions.set(id, Date.now() + 30 * DAY)
        return send(res, 303, 'text/plain', '', {
            Location: '/',
            'Set-Cookie': `${COOKIE}=${id}; Path=/; HttpOnly; SameSite=Strict; Max-Age=${30 * 24 * 3600}`
        })
    }

    if (path === '/logout') {
        const m = (req.headers.cookie || '').match(new RegExp(`${COOKIE}=([a-f0-9]{64})`))
        if (m) sessions.delete(m[1])
        return send(res, 303, 'text/plain', '', {
            Location: '/',
            'Set-Cookie': `${COOKIE}=; Path=/; HttpOnly; SameSite=Strict; Max-Age=0`
        })
    }

    if (!signedIn(req)) {
        if (path.startsWith('/api/') || path.startsWith('/app/')) return json(res, 401, { error: 'sign in' })
        return send(res, 200, 'text/html; charset=utf-8', loginPage(url.searchParams.has('wrong')))
    }
    if (/^[A-Za-z0-9.:\-[\]]{1,100}$/.test(req.headers.host || '')) lastHost = req.headers.host

    if (path === '/' || path === '/index.html') return send(res, 200, 'text/html; charset=utf-8', PAGE)

    if (path === '/app/prompts' || path.startsWith('/app/prompts/')) return guarded(req, res, () => promptsRoute(req, res, path))
    if (path === '/app/accounts' || path.startsWith('/app/accounts/')) return guarded(req, res, () => accountsRoute(req, res, path))
    if (path === '/app/settings') return guarded(req, res, () => settingsRoute(req, res))
    if (path === '/app/notify' || path === '/app/notify/test') return guarded(req, res, () => notifyRoute(req, res, path))
    if (path === '/app/signin' && req.method === 'GET') return json(res, 200, { tracks: readDir(SIGNIN_DIR) })

    if (path.startsWith('/api/')) {
        const apiPath = path.slice(4)
        const ok = (req.method === 'GET' && READS.has(apiPath)) || (req.method === 'POST' && WRITES.has(apiPath))
        if (!ok) return json(res, 404, { error: 'not found' })
        // CSRF: the page sends this header; a form on another site can't.
        if (req.method === 'POST' && req.headers['x-requested-with'] !== 'dashboard') return json(res, 403, { error: 'forbidden' })
        try {
            const search = apiPath === '/logs' || apiPath === '/history' ? url.search : ''
            const r = await callApi(req.method, apiPath, search)
            return send(res, r.status, 'application/json', r.text)
        } catch {
            return json(res, 502, { error: 'The bot is still starting. Try again in a moment.' })
        }
    }

    send(res, 404, 'text/plain', 'not found')
})

setInterval(() => {
    const now = Date.now()
    for (const [id, exp] of sessions) if (exp < now) sessions.delete(id)
}, 3600 * 1000).unref()

server.listen(PORT, '0.0.0.0', () => console.log(`[dashboard] listening on ${PORT}`))
process.on('SIGTERM', () => server.close(() => process.exit(0)))

// ---- The page ----------------------------------------------------------------
const STYLE = String.raw`
:root{color-scheme:light dark;--bg:#f5f6f8;--card:#fff;--fg:#1d2330;--mut:#5b6472;--line:#e5e7eb;--field:#fff;--acc:#0b6bcb;--acc2:#eef5fd;--ok:#15803d;--bad:#b91c1c;--warn:#b45309;--warnbg:#fffbeb;--warnline:#d97706;--dot:#eef0f3}
@media (prefers-color-scheme:dark){:root{--bg:#0f1218;--card:#181c24;--fg:#e6e8ec;--mut:#a3acba;--line:#2a303b;--field:#11151c;--acc:#4ea1f3;--acc2:#16263a;--ok:#4ade80;--bad:#f87171;--warn:#fbbf24;--warnbg:#2a2210;--warnline:#d97706;--dot:#262c36}}
*{box-sizing:border-box}[hidden]{display:none!important}body{margin:0;font:15px/1.5 system-ui,-apple-system,Segoe UI,Roboto,sans-serif;background:var(--bg);color:var(--fg)}
main{max-width:1040px;margin:0 auto;padding:24px 20px 48px;display:flex;flex-direction:column;gap:20px}
h1{font-size:22px;margin:0}h2{font-size:19px;margin:2px 0 6px}h3{font-size:15px;margin:16px 0 0}
.top{display:flex;align-items:center;gap:12px;flex-wrap:wrap}.top .sp{flex:1}
button,.btn{font:inherit;border:1px solid var(--line);background:var(--card);color:var(--fg);padding:10px 16px;border-radius:8px;cursor:pointer;text-decoration:none;min-height:44px;display:inline-flex;align-items:center;gap:8px}
button.main{background:var(--acc);border-color:var(--acc);color:#fff;font-weight:600}button:disabled{opacity:.5;cursor:default}
button.small{padding:6px 12px;min-height:38px}button.danger{color:var(--bad)}
.iconbtn{width:44px;height:44px;padding:0;justify-content:center}
.add{border:1px dashed var(--acc);color:var(--acc);font-weight:600}
.link{border:0;background:none;color:var(--acc);font-weight:600;padding:8px 0;min-height:40px}
.pill{display:inline-block;padding:2px 12px;border-radius:999px;font-weight:600;font-size:13px;border:1px solid currentColor}
.ok{color:var(--ok)}.bad{color:var(--bad)}.warn{color:var(--warn)}.mut{color:var(--mut)}
.card{background:var(--card);border:1px solid var(--line);border-radius:14px;padding:22px}
.eyebrow{margin:0;font-size:13px;font-weight:600;letter-spacing:.05em;text-transform:uppercase;color:var(--mut)}
.lead{margin:0 0 12px;font-size:14px;color:var(--mut)}
nav.steps{display:grid;grid-template-columns:repeat(auto-fit,minmax(150px,1fr));gap:10px}
nav.steps a{display:flex;gap:10px;align-items:center;padding:12px;border-radius:12px;text-decoration:none;color:var(--fg);background:var(--card);border:1px solid var(--line);min-height:44px}
nav.steps a.on{border:2px solid var(--acc)}nav.steps a.need{border:2px solid var(--warnline)}
nav.steps small{display:block;font-size:12.5px;color:var(--mut)}
.dot{width:30px;height:30px;flex:none;border-radius:50%;display:grid;place-items:center;font-weight:700;font-size:14px;background:var(--dot);color:var(--mut)}
.dot.done{background:var(--ok);color:#fff}.dot.on{background:var(--acc);color:#fff}.dot.need{background:var(--warnline);color:#fff}.dot.fail{background:var(--bad);color:#fff}
table{width:100%;border-collapse:collapse;font-size:14px}td,th{text-align:left;padding:8px;border-bottom:1px solid var(--line)}th{color:var(--mut);font-weight:600;font-size:13px}
.num{text-align:right;font-variant-numeric:tabular-nums}.scroll{overflow-x:auto}tr.sel{background:var(--acc2)}
label.f{display:block;margin:8px 0 4px;font-weight:600;font-size:14px}.hint{font-size:12.5px;color:var(--mut);margin:2px 0 0}
input.f,select.f,textarea.f{width:100%;font:inherit;padding:10px;border-radius:8px;border:1px solid var(--line);background:var(--field);color:var(--fg)}
textarea.f{font:13.5px/1.5 ui-monospace,Consolas,monospace}
code{font:12px ui-monospace,Consolas,monospace;color:var(--mut)}
.grid2{display:grid;grid-template-columns:1fr 1fr;gap:4px 16px}.grid3{display:grid;grid-template-columns:1fr 1fr 1fr;gap:4px 16px}
@media (max-width:700px){.grid2,.grid3{grid-template-columns:1fr}}
.check{display:flex;gap:10px;align-items:center;min-height:40px}.check input{width:20px;height:20px;flex:none}
.row{display:flex;gap:10px;align-items:center;flex-wrap:wrap;margin-top:14px}
form.box{margin-top:16px;padding:18px;border:2px solid var(--acc);border-radius:12px}
.tabs{display:flex;gap:8px;flex-wrap:wrap;margin-bottom:18px}
.tabs button{border-radius:999px;flex-direction:column;align-items:flex-start;gap:0;line-height:1.3;padding:8px 14px}
.tabs button.sel{background:var(--acc2);border:2px solid var(--acc)}.tabs small{font-size:12px}
ol.flow{list-style:none;margin:0;padding:0}ol.flow li{display:flex;gap:14px}
.rail{display:flex;flex-direction:column;align-items:center}.rail .dot{width:28px;height:28px;font-size:13px}
.line{width:2px;flex:1;min-height:14px;background:var(--line)}.line.done{background:var(--ok)}
.stepbody{padding-bottom:16px;flex:1;min-width:0}.stepbody p{margin:2px 0 0}.stepbody .t{margin-top:3px;font-weight:600}
.badge{font-weight:500;font-size:13px;margin-left:6px}
.ask{margin-top:10px;padding:14px;border:2px solid var(--warnline);border-radius:10px;background:var(--warnbg);display:flex;gap:10px;align-items:flex-end;flex-wrap:wrap}
.ask .grow{flex:1 1 240px}.ask input{font-size:17px}.bignum{font-size:48px;font-weight:700;letter-spacing:.05em;line-height:1.1}
.tiles{display:grid;grid-template-columns:repeat(auto-fit,minmax(200px,1fr));gap:12px}
.tile{border:1px solid var(--line);border-radius:10px;padding:14px}.tile p{margin:0}.tile .v{font-size:26px;font-weight:700;font-variant-numeric:tabular-nums}
pre#logbox{margin:0;background:#0f1218;color:#d6dbe4;border-radius:10px;padding:14px;font:12.5px/1.5 ui-monospace,Consolas,monospace;max-height:360px;overflow:auto;white-space:pre-wrap;word-break:break-word}
.devhead{margin:0 0 10px;font-size:13px;font-weight:600;color:var(--mut)}
`

function loginPage(wrong) {
    return `<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Microsoft Rewards - sign in</title><style>${STYLE}</style></head><body><main style="max-width:420px">
<div class="card"><h1>Microsoft Rewards</h1>
<p class="mut">Type the password from the app's logs (the box marked CREDENTIALS).</p>
<form method="post" action="/login"><input class="f" name="password" type="password" autofocus required autocomplete="current-password" aria-label="Password">
<p><button class="main" style="width:100%;justify-content:center">Sign in</button></p></form>
${wrong ? '<p class="bad">That password is not right. Try again.</p>' : ''}
</div></main></body></html>`
}

const CHECK_SVG = '<svg aria-hidden="true" width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12l5 5L20 7"/></svg>'

const BODY = String.raw`<main>
<header class="top"><h1>Microsoft Rewards</h1><span id="state" class="pill mut">...</span><span class="sp"></span>
<button id="run" class="main">Run now</button><button id="stop">Stop</button>
<a class="btn iconbtn" href="/logout" aria-label="Sign out" title="Sign out"><svg aria-hidden="true" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><path d="M16 17l5-5-5-5"/><path d="M21 12H9"/></svg></a></header>
<div id="msg" class="mut" style="min-height:1.5em;margin:-10px 0 -10px"></div>
<nav class="steps" id="steps" aria-label="Steps"></nav>

<section class="card" id="accounts"><p class="eyebrow">Step 1</p><h2>Microsoft accounts</h2>
<div id="acctlist" class="mut">Loading...</div>
<div class="row" id="addrow"><button class="add" id="addbtn" type="button"><svg aria-hidden="true" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><path d="M12 5v14M5 12h14"/></svg><span id="addtext">Add account</span></button><span id="acctmsg" class="ok"></span></div>
<form id="acctform" class="box" autocomplete="off" hidden>
<h3 id="formtitle" style="margin:0 0 4px;font-size:16px">New account</h3><p class="hint" id="formsub" style="font-size:13.5px"></p>
<div class="grid2">
<div style="grid-column:1/-1"><label class="f" for="f_method">How should the bot sign in?</label>
<select class="f" id="f_method">
<option value="auto">Automatic: password and authenticator key (no help needed)</option>
<option value="phone">Approve on my phone (Microsoft Authenticator)</option>
<option value="sms">Code by text message (I type it on this page)</option>
<option value="email">Code by email (I type it on this page)</option>
</select><p class="hint" id="methodhint"></p></div>
<div><label class="f" for="f_email">Microsoft email</label><input class="f" id="f_email" type="email" required placeholder="you@outlook.com"></div>
<div><label class="f" for="f_password">Password <span class="mut" id="pwopt" style="font-weight:400"></span></label><input class="f" id="f_password" type="password" autocomplete="new-password"></div>
<div id="totpbox"><label class="f" for="f_totp">Authenticator key</label><input class="f" id="f_totp" type="text" spellcheck="false">
<details style="margin-top:6px"><summary class="hint" style="cursor:pointer;color:var(--acc)">How do I get the authenticator key?</summary><ol class="hint">
<li>Open account.microsoft.com/security and sign in.</li>
<li>Choose <b>Advanced security options</b>. Make sure the account has a password.</li>
<li>Under <b>Ways to prove who you are</b>, choose <b>Add a new way to sign in or verify</b>, then <b>Use an app</b>.</li>
<li>Choose <b>Set up a different authenticator app</b>, then <b>I can't scan the bar code</b>.</li>
<li>Copy the secret key into the box above. Also add it to your own authenticator app, then finish the steps there.</li></ol></details></div>
<div><label class="f" for="f_recovery">Recovery email <span class="mut" style="font-weight:400">(optional)</span></label><input class="f" id="f_recovery" type="email"></div>
</div>
<button type="button" class="link" id="morebtn" aria-expanded="false">More options: country, language, proxy</button>
<div id="more" class="grid2" hidden>
<div><label class="f" for="f_geo">Country</label><input class="f" id="f_geo" placeholder="auto"><p class="hint">auto, or two letters like NZ. <code>GEO_LOCALE</code></p></div>
<div><label class="f" for="f_lang">Language</label><input class="f" id="f_lang" placeholder="en"><p class="hint">Like en, nl or pt-BR. <code>LANG_CODE</code></p></div>
<div><label class="f" for="f_purl">Proxy address <span class="mut" style="font-weight:400">(optional)</span></label><input class="f" id="f_purl" placeholder="http://192.168.1.10 or socks5://..."></div>
<div><label class="f" for="f_pport">Proxy port</label><input class="f" id="f_pport" inputmode="numeric" placeholder="8080"></div>
<div><label class="f" for="f_puser">Proxy username</label><input class="f" id="f_puser"></div>
<div><label class="f" for="f_ppass">Proxy password</label><input class="f" id="f_ppass" type="password" autocomplete="new-password"></div>
</div>
<div class="row"><button class="main" id="savebtn">Add account</button><button type="button" id="cancelbtn">Cancel</button><span id="formerr" class="bad"></span></div>
</form></section>

<section class="card" id="signin"><p class="eyebrow">Step 2</p><h2>Sign in to Microsoft</h2>
<p class="lead" id="signinintro"></p>
<div class="tabs" role="tablist" aria-label="Accounts" id="tabs"></div>
<p class="devhead" id="devhead"></p>
<ol class="flow" id="flow"></ol>
<div id="loose"></div></section>

<section class="card" id="points"><p class="eyebrow">Step 3</p><h2>Points and runs</h2>
<div class="tiles"><div class="tile"><p class="mut">Points now (all accounts)</p><p class="v" id="pnow">-</p></div>
<div class="tile"><p class="mut">Earned last run</p><p class="v ok" id="pgot">-</p></div>
<div class="tile"><p class="mut">Next run</p><p id="pnext" style="font-weight:600;margin-top:4px">-</p></div></div>
<div id="peracct" class="scroll" style="margin-top:16px"></div>
<h3>Recent runs</h3><div id="runs" class="scroll mut">Loading...</div></section>

<section class="card" id="settings"><p class="eyebrow">Step 4</p><h2>Settings</h2>
<p class="lead">Saved on your server and used from the next run. The name under each one is the app setting it replaces.</p>
<form id="setform" autocomplete="off">
<h3>When it runs</h3>
<div class="grid3">
<div><label class="f" for="s_time">Daily run time</label><input class="f" id="s_time" type="time"><input class="f" id="s_cron" hidden spellcheck="false"><p class="hint">Plus a short random wait. <code>CRON_SCHEDULE</code></p></div>
<div><label class="f" for="s_tz">Time zone</label><input class="f" id="s_tz" spellcheck="false" placeholder="Pacific/Auckland"><p class="hint">Changes when the app restarts. <code>TZ</code></p></div>
<div><label class="f" for="s_pw">Page password</label><input class="f" id="s_pw" type="password" autocomplete="new-password" placeholder="Leave empty to keep"><p class="hint" id="pwhint"><code>DASHBOARD_PASSWORD</code></p></div>
</div>
<label class="check"><input type="checkbox" id="s_runOnStart"><span>Run once when the app starts <code>RUN_ON_START</code></span></label>
<h3>How it works</h3>
<div class="grid3">
<div><label class="f" for="s_dmin">Shortest wait between tasks</label><input class="f" id="s_dmin"><p class="hint"><code>CONFIG_TASK_DELAY_MIN</code></p></div>
<div><label class="f" for="s_dmax">Longest wait between tasks</label><input class="f" id="s_dmax"><p class="hint"><code>CONFIG_TASK_DELAY_MAX</code></p></div>
<div><label class="f" for="s_att">Tries for "Search on Bing" tasks</label><input class="f" id="s_att" type="number" min="1" max="10"><p class="hint"><code>CONFIG_SEARCH_ON_BING_MAX_ATTEMPTS</code></p></div>
</div>
<div class="grid2" style="margin-top:8px">
<label class="check"><input type="checkbox" id="s_readToEarn"><span>Do Read to Earn <code>CONFIG_WORKER_READ_TO_EARN</code></span></label>
<label class="check"><input type="checkbox" id="s_accountLocale"><span>Search in the account's language <code>CONFIG_SEARCH_USE_ACCOUNT_LOCALE</code></span></label>
<label class="check"><input type="checkbox" id="s_continueOnBotWarning"><span>Keep going after a Microsoft bot warning <span class="bad">(risky)</span> <code>CONFIG_CONTINUE_ON_BOT_WARNING</code></span></label>
<label class="check"><input type="checkbox" id="s_apiReport"><span>Extra search report (experimental) <code>CONFIG_EXPERIMENTAL_BROWSER_SEARCH_API_REPORT</code></span></label>
</div>
<div class="row"><button class="main">Save settings</button><span id="setmsg"></span></div>
</form></section>

<section class="card" id="notify"><p class="eyebrow">Step 5</p><h2>Notifications</h2>
<p class="lead">Get a message on your phone, in Discord, Telegram, ntfy, email and <a href="https://github.com/caronc/apprise/wiki" target="_blank" rel="noopener">100+ other services</a>, sent with Apprise.</p>
<form id="noteform" autocomplete="off">
<label class="f" for="n_urls">Apprise URLs, one per line</label>
<textarea class="f" id="n_urls" rows="3" spellcheck="false" placeholder="ntfy://ntfy.sh/my-topic"></textarea>
<p class="hint">Like <code>tgram://bottoken/chatid</code>, <code>discord://id/token</code> or <code>mailto://user:pass@gmail.com</code>. Saved on your server only.</p>
<p style="margin:14px 0 4px;font-weight:600;font-size:14px">Send a message when</p>
<div class="grid2">
<label class="check"><input type="checkbox" id="n_needs"><span><b>The bot needs you</b>: a code, phone digits or an approval, with a link to this page</span></label>
<label class="check"><input type="checkbox" id="n_done"><span>A run finishes, with the points earned</span></label>
<label class="check"><input type="checkbox" id="n_failed"><span>A run fails or is only partly done</span></label>
<label class="check"><input type="checkbox" id="n_warn"><span>Microsoft warns about bot activity</span></label>
</div>
<div class="row"><button class="main">Save</button><button type="button" id="testbtn">Send a test</button><span id="notemsg"></span></div>
</form></section>

<section class="card" id="log"><div class="row" style="margin:0 0 12px">
<div style="flex:1"><p class="eyebrow">Step 6</p><h2 style="margin:2px 0 0">Log</h2></div>
<span id="logmsg" class="ok"></span><button class="small" id="copylog" type="button">Copy</button><button class="small" id="clearlog" type="button">Clear</button></div>
<pre id="logbox">Loading...</pre></section>
<p class="mut" style="font-size:13px;margin:0">Microsoft does not allow bots: use it at your own risk.</p>
</main>`

const CLIENT = String.raw`
const $ = id => document.getElementById(id)
const el = (tag, text, cls) => { const e = document.createElement(tag); if (text != null) e.textContent = text; if (cls) e.className = cls; return e }
const num = v => typeof v === 'number' ? v.toLocaleString() : '-'
const when = v => { if (!v) return '-'; const d = new Date(v); return isNaN(d) ? String(v) : d.toLocaleString([], { dateStyle: 'medium', timeStyle: 'short' }) }
const CHECK = ${JSON.stringify(CHECK_SVG)}
async function req(path, method, body) {
  const r = await fetch(path, { method: method || 'GET', headers: method && method !== 'GET' ? { 'X-Requested-With': 'dashboard', 'Content-Type': 'application/json' } : {}, body: body ? JSON.stringify(body) : undefined })
  if (r.status === 401) { location.reload(); throw new Error('signed out') }
  let d = {}; try { d = await r.json() } catch (e) {}
  if (!r.ok) throw new Error(d.error || ('Error ' + r.status))
  return d
}
const api = (p, m) => req('/api' + p, m)
function table(head, rows) {
  const t = el('table'), tr = el('tr')
  head.forEach(([h, n]) => tr.appendChild(el('th', h, n ? 'num' : '')))
  t.appendChild(tr)
  rows.forEach(r => { const row = el('tr'); r.forEach(([v, cls]) => row.appendChild(el('td', v, cls || ''))); t.appendChild(row) })
  return t
}
function explain(err) {
  const e = String(err || '')
  if (/Manual (email|code) input|timed out/i.test(e)) return 'Nobody answered the sign-in question in time. Turn on notifications in step 5 so you hear about it.'
  if (/bot.?score|bot warning/i.test(e)) return 'Microsoft warned about bot activity, so the bot stopped for this account.'
  if (/EMAIL_VERIFICATION|email.?code|verify your email/i.test(e)) return 'Microsoft asked for a code sent to your email. Pick "Code by email" for the account, or add the password and authenticator key.'
  if (/OTP|TOTP|2FA|authenticator/i.test(e)) return 'Microsoft asked for an authenticator code. Add the authenticator key to the account.'
  if (/PASSWORD/i.test(e)) return 'Microsoft asked for the password. Check it in step 1.'
  if (/locked|suspend|ban/i.test(e)) return 'Microsoft has locked or limited this account. Sign in at rewards.microsoft.com to see why.'
  return e.slice(0, 160)
}

// ---- state shared by the steps
const S = { accounts: [], fromSettings: [], tracks: [], prompts: [], running: false, sel: null, picked: 0, lastRun: null, cron: '', logLines: [] }
const METHOD_TEXT = { auto: 'Automatic', phone: 'Approve on phone', sms: 'Text message code', email: 'Email code' }
const METHOD_HINT = {
  auto: 'Signs in by itself with your password and authenticator key. Nobody needs to be there.',
  phone: 'Step 2 shows a number when the bot signs in. Tap the same number in Microsoft Authenticator. Password is optional.',
  sms: 'Microsoft texts a code. Step 2 asks for it, and maybe the last 4 digits of your number. Password is optional.',
  email: 'Microsoft emails a code. Step 2 asks for it, and maybe your full email address. Password is optional.'
}
const OPEN = ['open', 'Open Microsoft sign-in', 'The bot opens the Microsoft sign-in page.']
const FLOWS = {
  auto: [OPEN, ['password', 'Enter the password', 'Uses the saved password.'], ['totp', 'Enter the authenticator code', 'Made from the saved authenticator key. Nobody needs to help.']],
  phone: [OPEN, ['request', 'Send a sign-in request', 'Microsoft sends a request to the Authenticator app on your phone.'], ['approve', 'Approve on your phone', 'Open Microsoft Authenticator and tap the number shown here.']],
  sms: [OPEN, ['choose', 'Choose text message', 'Picks the text-message option Microsoft offers.'], ['confirm', 'Confirm your phone number', 'Microsoft may ask for the last 4 digits of your number first.'], ['code', 'Type the code', 'The 6-digit code from the text message.']],
  email: [OPEN, ['choose', 'Choose email code', 'Picks the email-code option Microsoft offers.'], ['confirm', 'Confirm your email address', 'Microsoft may ask for the full address it hints at first.'], ['code', 'Type the code', 'The 6-digit code from the email.']]
}
const lc = v => String(v || '').toLowerCase()
const trackOf = email => S.tracks.find(t => lc(t.email) === lc(email))
const promptsOf = email => S.prompts.filter(p => lc(p.account) === lc(email))
function acctState(a) {
  const t = trackOf(a.email), ps = promptsOf(a.email)
  if (ps.length) return ['Needs you', 'warn']
  if (!t) return ['Not signed in yet', 'mut']
  const d = t.devices || {}, dd = d.desktop || {}, md = d.mobile || {}
  if (dd.status === 'failed' || md.status === 'failed') return ['Sign-in failed', 'bad']
  if (dd.status === 'needs' || md.status === 'needs') return ['Needs you', 'warn']
  if (dd.status === 'done' && md.status === 'done') return ['Signed in', 'ok']
  if (dd.status === 'working' || md.status === 'working') return ['Signing in...', 'mut']
  if (dd.status === 'done') return ['Desktop signed in', 'ok']
  return ['Not signed in yet', 'mut']
}

// ---- step bar
function drawSteps() {
  const anyNeed = S.prompts.length > 0
  const allSigned = S.accounts.length > 0 && S.accounts.every(a => acctState(a)[0] === 'Signed in')
  const urls = (S.notify && S.notify.urls || []).length
  const items = [
    ['accounts', 'Accounts', S.accounts.length ? S.accounts.length + ' added' : 'Add one first', S.accounts.length > 0],
    ['signin', 'Sign in', anyNeed ? 'Needs you' : allSigned ? 'All signed in' : S.running ? 'In progress' : 'Before each run', allSigned && !anyNeed],
    ['points', 'Points', S.lastRun && S.lastRun.collected != null ? '+' + S.lastRun.collected + ' last run' : 'After a run', !!(S.lastRun && S.lastRun.status === 'completed')],
    ['settings', 'Settings', S.timeText || 'Daily run', false],
    ['notify', 'Notifications', urls ? urls + ' service' + (urls > 1 ? 's' : '') : 'Off', urls > 0],
    ['log', 'Log', S.logLines.length + ' lines', false]
  ]
  const active = anyNeed ? 1 : !S.accounts.length ? 0 : S.running ? 2 : -1
  const nav = $('steps'); nav.replaceChildren()
  items.forEach(([id, title, sub, done], i) => {
    const a = el('a'); a.href = '#' + id
    const need = anyNeed && i === 1
    a.className = need ? 'need' : i === active ? 'on' : ''
    const d = el('span', null, 'dot ' + (need ? 'need' : i === active ? 'on' : done ? 'done' : ''))
    if (done && !need && i !== active) d.innerHTML = CHECK; else d.textContent = i + 1
    const txt = el('span'); txt.appendChild(el('strong', title)); txt.appendChild(el('small', sub))
    a.append(d, txt); nav.appendChild(a)
  })
}

// ---- step 1: accounts
let editing = -1
function setForm(a) {
  $('f_method').value = a ? a.method || 'auto' : 'auto'
  $('f_email').value = a ? a.email : ''
  $('f_password').value = ''; $('f_totp').value = ''; $('f_ppass').value = ''
  $('f_recovery').value = a ? a.recovery || '' : ''
  $('f_geo').value = a ? a.geo || 'auto' : 'auto'
  $('f_lang').value = a ? a.lang || 'en' : 'en'
  $('f_purl').value = a ? a.proxyUrl || '' : ''
  $('f_pport').value = a ? a.proxyPort || '' : ''
  $('f_puser').value = a ? a.proxyUser || '' : ''
  $('f_password').placeholder = a && a.hasPassword ? 'Saved (leave empty to keep)' : 'The password for account.microsoft.com'
  $('f_totp').placeholder = a && a.hasTotp ? 'Saved (leave empty to keep)' : 'like ABCD EFGH IJKL MNOP'
  $('f_ppass').placeholder = a && a.hasProxyPass ? 'Saved (leave empty to keep)' : ''
  showMore(!!a && ((a.geo && a.geo !== 'auto') || (a.lang && a.lang !== 'en') || !!a.proxyUrl))
  methodChanged()
}
function showMore(on) { $('more').hidden = !on; $('morebtn').setAttribute('aria-expanded', String(on)); $('morebtn').textContent = on ? 'Hide more options' : 'More options: country, language, proxy' }
function openForm(i) {
  editing = i; const a = i >= 0 ? S.accounts[i] : null
  setForm(a)
  $('formtitle').textContent = a ? 'Edit ' + a.email : 'New account'
  $('formsub').textContent = a ? 'Saved details are filled in. Leave password, key and proxy password empty to keep the saved ones.' : 'Saved on your server only. Used from the next run.'
  $('savebtn').textContent = a ? 'Save changes' : 'Add account'
  $('formerr').textContent = ''; $('acctmsg').textContent = ''
  $('acctform').hidden = false; $('addrow').hidden = true
  drawAccounts(); $('f_email').focus()
}
function closeForm() { editing = -1; $('acctform').hidden = true; $('addrow').hidden = false; drawAccounts() }
function methodChanged() {
  const m = $('f_method').value
  $('methodhint').textContent = METHOD_HINT[m] || ''
  $('totpbox').hidden = m !== 'auto'
  $('pwopt').textContent = m === 'auto' ? '' : '(optional)'
}
function drawAccounts() {
  const box = $('acctlist'); box.className = ''; box.replaceChildren()
  $('addtext').textContent = S.accounts.length ? 'Add another account' : 'Add account'
  if (!S.accounts.length) {
    box.appendChild(el('p', S.fromSettings.length
      ? 'Right now the bot uses the account set in the app settings: ' + S.fromSettings.join(', ') + '. Add it here to manage it on this page; accounts here replace the app settings.'
      : 'No accounts yet. Add the Microsoft account the bot should collect points for.', 'mut'))
    return
  }
  const t = table([['Account'], ['Signs in with'], ['Country'], ['Proxy'], ['']], [])
  S.accounts.forEach((a, i) => {
    const row = el('tr'); if (i === editing) row.className = 'sel'
    const e = el('td', a.email); e.style.fontWeight = '600'; row.appendChild(e)
    row.appendChild(el('td', METHOD_TEXT[a.method] || 'Automatic'))
    row.appendChild(el('td', a.geo && a.geo !== 'auto' ? a.geo : 'Automatic', 'mut'))
    row.appendChild(el('td', a.proxyUrl ? a.proxyUrl + (a.proxyPort ? ':' + a.proxyPort : '') : 'None', 'mut'))
    const td = el('td'); td.style.textAlign = 'right'; td.style.whiteSpace = 'nowrap'
    const ed = el('button', 'Edit', 'small'); ed.type = 'button'; ed.onclick = () => openForm(i)
    const rm = el('button', 'Remove', 'small danger'); rm.type = 'button'; rm.style.marginLeft = '6px'
    rm.onclick = async () => {
      if (!confirm('Remove ' + a.email + ' from the bot?')) return
      try { gotAccounts(await req('/app/accounts/' + i, 'DELETE')); closeForm() } catch (err) { $('acctmsg').textContent = err.message; $('acctmsg').className = 'bad' }
    }
    td.append(ed, rm); row.appendChild(td); t.appendChild(row)
  })
  const s = el('div', null, 'scroll'); s.appendChild(t); box.appendChild(s)
}
function gotAccounts(d) { S.accounts = d.accounts || []; S.fromSettings = d.fromSettings || []; drawAccounts(); drawSignin(); drawSteps() }
$('addbtn').onclick = () => openForm(-1)
$('cancelbtn').onclick = closeForm
$('morebtn').onclick = () => showMore($('more').hidden)
$('f_method').onchange = methodChanged
$('acctform').onsubmit = async ev => {
  ev.preventDefault()
  const body = { method: $('f_method').value, email: $('f_email').value, password: $('f_password').value, totp: $('f_totp').value, recovery: $('f_recovery').value,
    geo: $('f_geo').value || 'auto', lang: $('f_lang').value || 'en', proxyUrl: $('f_purl').value, proxyPort: $('f_pport').value, proxyUser: $('f_puser').value, proxyPass: $('f_ppass').value }
  $('formerr').textContent = 'Saving...'
  try {
    gotAccounts(await req('/app/accounts' + (editing >= 0 ? '/' + editing : ''), 'POST', body)); closeForm()
    $('acctmsg').textContent = 'Saved. Press Run now to sign in and collect points.'; $('acctmsg').className = 'ok'
  } catch (e) { $('formerr').textContent = e.message }
}

// ---- step 2: sign in
let flowKey = ''
function askBox(p) {
  if (p.kind === 'approve') {
    const box = el('div', null, 'ask')
    const left = el('div'); left.appendChild(el('p', p.number ? 'Tap this number in Microsoft Authenticator' : 'Approve the sign-in in Microsoft Authenticator', 'warn'))
    if (p.number) left.appendChild(el('p', p.number, 'bignum'))
    box.appendChild(left)
    const sec = el('p', p.secondsLeft + ' seconds left. The page moves on by itself once Microsoft sees the approval.', 'warn'); sec.style.flexBasis = '100%'; sec.style.margin = '0'; sec.dataset.left = p.expiresAt
    box.appendChild(sec)
    return box
  }
  const f = el('form', null, 'ask')
  const g = el('div', null, 'grow')
  const id = 'ask_' + p.id
  const lab = el('label', p.kind === 'email-address' ? 'Full email address' : p.kind === 'phone-digits' ? 'Last 4 digits of your phone number' : p.via === 'sms' ? 'Code from the text message' : p.via === 'email' ? 'Code from the email' : 'Code Microsoft sent', 'f'); lab.htmlFor = id; lab.style.marginTop = '0'
  const inp = el('input', null, 'f'); inp.id = id
  if (p.kind === 'email-address') { inp.type = 'email'; inp.placeholder = 'name@example.com' }
  else { inp.inputMode = 'numeric'; inp.autocomplete = 'one-time-code'; inp.placeholder = p.kind === 'phone-digits' ? '1234' : '123456' }
  g.append(lab, inp)
  const b = el('button', 'Send', 'main')
  const msg = el('p', p.question || '', 'hint'); msg.style.flexBasis = '100%'
  const sec = el('p', p.secondsLeft + ' seconds left.', 'warn'); sec.style.flexBasis = '100%'; sec.style.margin = '0'; sec.dataset.left = p.expiresAt
  f.append(g, b, msg, sec)
  f.onsubmit = async ev => {
    ev.preventDefault(); b.disabled = true; msg.textContent = 'Sending...'; msg.className = 'hint'
    try { await req('/app/prompts/' + p.id, 'POST', { answer: inp.value }); msg.textContent = 'Sent. The steps move on in a moment.'; msg.className = 'ok' }
    catch (e) { msg.textContent = e.message; msg.className = 'bad'; b.disabled = false }
  }
  return f
}
function drawSignin() {
  $('signinintro').textContent = S.accounts.length
    ? 'The bot signs in before each run. Pick an account to follow its sign-in; when a step needs you, a box opens right there. It signs in twice: as a desktop browser, then as a phone for mobile searches.'
    : 'Add an account in step 1 first.'
  // Follow the account that needs you, else the one signing in, else the picked one.
  const need = S.accounts.findIndex(a => promptsOf(a.email).length)
  const busy = S.accounts.findIndex(a => acctState(a)[0] === 'Signing in...')
  const sel = need >= 0 && S.sel == null ? need : S.sel != null ? S.sel : busy >= 0 ? busy : S.picked
  const idx = Math.min(sel, Math.max(0, S.accounts.length - 1))
  const a = S.accounts[idx]
  const tabs = $('tabs'); tabs.replaceChildren()
  S.accounts.forEach((x, i) => {
    const [st, cls] = acctState(x)
    const b = el('button', null, i === idx ? 'sel' : ''); b.type = 'button'; b.setAttribute('role', 'tab'); b.setAttribute('aria-selected', String(i === idx))
    b.appendChild(el('strong', x.email)); b.appendChild(el('small', (METHOD_TEXT[x.method] || 'Automatic') + ' · ' + st, cls))
    b.onclick = () => { S.sel = i; S.picked = i; flowKey = ''; drawSignin() }
    tabs.appendChild(b)
  })
  if (!a) { $('flow').replaceChildren(); $('devhead').textContent = ''; $('loose').replaceChildren(); return }
  const t = trackOf(a.email), ps = promptsOf(a.email)
  const devName = t && t.current === 'mobile' ? 'mobile' : 'desktop'
  const d = (t && t.devices && t.devices[devName]) || { status: 'idle' }
  const steps = FLOWS[a.method] || FLOWS.auto
  const key = JSON.stringify([a.email, a.method, t && t.devices, t && t.current, ps.map(p => p.id || 'approve' + p.createdAt)])
  if (key === flowKey) {
    document.querySelectorAll('[data-left]').forEach(n => { const s = Math.max(0, Math.round((Number(n.dataset.left) - Date.now()) / 1000)); n.firstChild.textContent = n.textContent.replace(/^\d+/, s) })
    return
  }
  flowKey = key
  $('devhead').textContent = !t ? 'No sign-in yet in this app session. It starts with the next run.'
    : (devName === 'mobile' ? 'Now: the phone browser (second sign-in)' : 'Now: the desktop browser') + (d.note && d.status !== 'failed' ? ' · ' + d.note : '')
  let at = steps.findIndex(s => s[0] === d.step)
  if (at < 0) at = d.step && d.step !== 'done' ? 1 : 0
  const rows = steps.map((s, i) => {
    const st = d.status === 'done' ? 'done' : d.status === 'idle' || !d.status ? 'todo' : i < at ? 'done' : i === at ? d.status : 'todo'
    return { title: s[1], detail: s[2], st }
  })
  const dev = k => (t && t.devices && t.devices[k]) || {}
  rows.push({ title: 'Desktop browser signed in', detail: 'Saved, so the next runs usually don’t ask again.', st: dev('desktop').status === 'done' ? 'done' : dev('desktop').status === 'failed' ? 'failed' : 'todo', note: dev('desktop').status === 'failed' ? dev('desktop').note : '' })
  rows.push({ title: 'Phone browser signed in', detail: 'A second sign-in as a phone, for mobile searches. Microsoft may ask once more.', st: dev('mobile').status === 'done' ? 'done' : dev('mobile').status === 'failed' ? 'failed' : 'todo', note: dev('mobile').status === 'failed' ? dev('mobile').note : '' })
  if (d.status === 'failed') { const r = rows[Math.min(at, steps.length - 1)]; r.st = 'failed'; r.note = d.note }
  const ol = $('flow'); ol.replaceChildren()
  let placed = false
  rows.forEach((r, i) => {
    const li = el('li'), rail = el('div', null, 'rail')
    const dot = el('span', null, 'dot ' + (r.st === 'done' ? 'done' : r.st === 'needs' ? 'need' : r.st === 'working' ? 'on' : r.st === 'failed' ? 'fail' : ''))
    if (r.st === 'done') dot.innerHTML = CHECK; else dot.textContent = i + 1
    rail.append(dot, el('span', null, 'line' + (r.st === 'done' && i < rows.length - 1 ? ' done' : '')))
    if (i === rows.length - 1) rail.lastChild.style.background = 'transparent'
    const body = el('div', null, 'stepbody'), title = el('p', r.title, 't')
    if (r.st !== 'done' && r.st !== 'todo') title.appendChild(el('span', r.st === 'needs' ? 'Needs you' : r.st === 'failed' ? 'Failed' : 'Working...', 'badge ' + (r.st === 'failed' ? 'bad' : r.st === 'needs' ? 'warn' : 'mut')))
    if (r.st === 'todo') title.className = 't mut'
    body.append(title, el('p', r.note ? explain(r.note) : r.detail, r.note ? 'bad' : 'hint'))
    if (r.st === 'needs' && ps.length && !placed) { ps.forEach(p => body.appendChild(askBox(p))); placed = true }
    li.append(rail, body); ol.appendChild(li)
  })
  const loose = $('loose'); loose.replaceChildren()
  if (ps.length && !placed) ps.forEach(p => loose.appendChild(askBox(p)))
  // Questions for no listed account (accounts from the app settings).
  S.prompts.filter(p => !S.accounts.some(x => lc(x.email) === lc(p.account))).forEach(p => loose.appendChild(askBox(p)))
}
async function pollSignin() {
  try {
    const [p, s] = await Promise.all([req('/app/prompts'), req('/app/signin')])
    S.prompts = p.prompts || []; S.tracks = s.tracks || []
    if (!S.prompts.length && S.sel != null && S.sel !== S.picked) S.sel = null
    drawSignin(); drawSteps(); drawState()
  } catch (e) {}
}

// ---- header + step 3
function drawState() {
  const st = $('state')
  if (S.prompts.length) { st.textContent = 'Needs you in step 2'; st.className = 'pill warn' }
  else if (S.running) { st.textContent = 'Running'; st.className = 'pill mut' }
  else if (S.running === false) { st.textContent = 'Waiting for the next run'; st.className = 'pill ok' }
  $('run').disabled = !!S.running; $('stop').disabled = !S.running
}
async function refresh() {
  try { const s = await api('/status'); S.running = !!(s.running != null ? s.running : s.state && s.state !== 'idle') } catch (e) { S.running = null; $('state').textContent = 'Starting...'; $('state').className = 'pill mut' }
  drawState()
  try {
    const [p, h] = await Promise.all([api('/points'), api('/history?limit=10')])
    const runs = h.runs || []; S.lastRun = runs[0] || null
    const live = (p.accounts && p.accounts.length) ? p.accounts.map(a => ({ email: a.email, balance: a.finalPoints != null ? a.finalPoints : a.live && a.live.balance, got: a.collectedPoints != null ? a.collectedPoints : a.live && a.live.gained, ok: a.success, err: a.error }))
      : ((runs[0] && runs[0].accounts) || []).map(a => ({ email: a.email, balance: a.currentBalance, got: a.collected, ok: a.success, err: a.error }))
    const total = live.reduce((n, a) => n + (typeof a.balance === 'number' ? a.balance : 0), 0)
    const got = live.reduce((n, a) => n + (typeof a.got === 'number' ? a.got : 0), 0)
    $('pnow').textContent = live.length ? total.toLocaleString() : '-'
    $('pgot').textContent = live.length ? '+' + got.toLocaleString() : '-'
    const pa = $('peracct'); pa.replaceChildren()
    if (live.length > 0) pa.appendChild(table([['Account'], ['Points now', 1], ['Earned', 1], ['Result']],
      live.map(a => [[a.email], [num(a.balance), 'num'], [num(a.got), 'num'], [a.ok === false ? explain(a.err) || 'Problem' : a.ok ? 'OK' : '-', a.ok === false ? 'bad' : a.ok ? 'ok' : 'mut']])))
    const box = $('runs')
    if (runs.length) {
      box.className = 'scroll'
      box.replaceChildren(table([['Started'], ['Result'], ['Why'], ['Points earned', 1]], runs.map(r => {
        const bad = (r.accounts || []).find(a => a.success === false)
        const word = r.status === 'completed' ? 'Done' : r.status === 'partial' ? 'Partly done' : r.status === 'failed' ? 'Failed' : r.status || '-'
        return [[when(r.startedAt)], [word, r.status === 'completed' ? 'ok' : 'warn'], [bad ? explain(bad.error) : '', 'mut'], [num(r.collected), 'num']]
      })))
    } else { box.textContent = 'No finished runs yet.' }
  } catch (e) {}
  try {
    const l = await api('/logs' + (lastLog == null ? '?limit=300' : '?limit=300&afterId=' + lastLog))
    const rows = l.logs || []
    if (lastLog != null && typeof l.latestLogId === 'number' && l.latestLogId < lastLog) { S.logLines = []; lastLog = null }
    rows.forEach(r => {
      const who = r.user ? '[' + r.user + '] ' : '', title = r.title ? r.title + ': ' : ''
      S.logLines.push(new Date(r.ts || r.receivedAt || Date.now()).toLocaleTimeString() + '  ' + who + title + (r.message != null ? r.message : r.raw || ''))
      if (typeof r.id === 'number') lastLog = r.id
    })
    S.logLines = S.logLines.slice(-500)
    const box = $('logbox'), atEnd = box.scrollTop + box.clientHeight >= box.scrollHeight - 20
    box.textContent = S.logLines.length ? S.logLines.join('\n') : 'Nothing in the log yet.'
    if (atEnd || rows.length === S.logLines.length) box.scrollTop = box.scrollHeight
  } catch (e) {}
  drawSteps()
}
let lastLog = null
async function act(path, text) {
  $('msg').textContent = text; $('msg').className = 'mut'
  try { await api(path, 'POST'); $('msg').textContent = text + ' Done.' } catch (e) { $('msg').textContent = e.message; $('msg').className = 'bad' }
  setTimeout(refresh, 800)
}
$('run').onclick = () => act('/start', 'Starting a run...')
$('stop').onclick = () => { if (confirm('Stop the run that is going now?')) act('/stop', 'Stopping...') }

// ---- step 4: settings
const BOOLS = ['runOnStart', 'readToEarn', 'accountLocale', 'continueOnBotWarning', 'apiReport']
async function loadSettings() {
  try {
    const d = await req('/app/settings'), s = d.settings
    const m = /^(\d{1,2})\s+(\d{1,2})\s+\*\s+\*\s+\*$/.exec(String(d.cron || '').trim())
    $('s_time').hidden = !m && !!d.cron; $('s_cron').hidden = !!m || !d.cron
    if (m) $('s_time').value = m[2].padStart(2, '0') + ':' + m[1].padStart(2, '0'); else $('s_cron').value = d.cron || ''
    S.timeText = m ? 'Daily at ' + $('s_time').value : d.cron ? 'Schedule: ' + d.cron : 'No daily run'
    $('pnext').textContent = (m ? 'Every day at ' + $('s_time').value : d.cron ? 'On "' + d.cron + '"' : 'No daily run') + ' (' + d.timezoneNow + ')'
    $('s_tz').value = s.tz; $('s_dmin').value = s.taskDelayMin; $('s_dmax').value = s.taskDelayMax; $('s_att').value = s.searchAttempts
    BOOLS.forEach(k => { $('s_' + k).checked = !!s[k] })
    $('s_pw').disabled = !!d.passwordFromEnv
    $('pwhint').innerHTML = d.passwordFromEnv ? 'Set in the app settings; change it there. <code>DASHBOARD_PASSWORD</code>' : '<code>DASHBOARD_PASSWORD</code>'
    drawSteps()
  } catch (e) { $('setmsg').textContent = e.message; $('setmsg').className = 'bad' }
}
$('setform').onsubmit = async ev => {
  ev.preventDefault()
  const body = { tz: $('s_tz').value, taskDelayMin: $('s_dmin').value, taskDelayMax: $('s_dmax').value, searchAttempts: Number($('s_att').value), password: $('s_pw').value }
  if (!$('s_time').hidden) body.time = $('s_time').value; else body.cron = $('s_cron').value
  BOOLS.forEach(k => { body[k] = $('s_' + k).checked })
  $('setmsg').textContent = 'Saving...'; $('setmsg').className = 'mut'
  try {
    const r = await req('/app/settings', 'POST', body); $('s_pw').value = ''
    $('setmsg').textContent = 'Saved. Used from the next run.' + (r.restartForTimezone ? ' Restart the app for the new time zone.' : ''); $('setmsg').className = 'ok'
    loadSettings()
  } catch (e) { $('setmsg').textContent = e.message; $('setmsg').className = 'bad' }
}

// ---- step 5: notifications
const EV = ['needs', 'done', 'failed', 'warn']
function gotNotify(n) { S.notify = n; $('n_urls').value = (n.urls || []).join('\n'); EV.forEach(k => { $('n_' + k).checked = !!(n.events && n.events[k]) }); drawSteps() }
const noteBody = () => { const events = {}; EV.forEach(k => { events[k] = $('n_' + k).checked }); return { urls: $('n_urls').value, events } }
$('noteform').onsubmit = async ev => {
  ev.preventDefault(); $('notemsg').textContent = 'Saving...'; $('notemsg').className = 'mut'
  try { gotNotify(await req('/app/notify', 'POST', noteBody())); $('notemsg').textContent = 'Saved.'; $('notemsg').className = 'ok' }
  catch (e) { $('notemsg').textContent = e.message; $('notemsg').className = 'bad' }
}
$('testbtn').onclick = async () => {
  $('notemsg').textContent = 'Sending...'; $('notemsg').className = 'mut'; $('testbtn').disabled = true
  try { await req('/app/notify/test', 'POST', noteBody()); $('notemsg').textContent = 'Sent. Check your phone or app.'; $('notemsg').className = 'ok' }
  catch (e) { $('notemsg').textContent = e.message; $('notemsg').className = 'bad' }
  $('testbtn').disabled = false
}

// ---- step 6: log
function flash(id, text) { $(id).textContent = text; setTimeout(() => { $(id).textContent = '' }, 2500) }
$('copylog').onclick = async () => {
  const text = S.logLines.join('\n')
  try {
    if (navigator.clipboard && window.isSecureContext) await navigator.clipboard.writeText(text)
    else { const ta = el('textarea'); ta.value = text; ta.style.position = 'fixed'; ta.style.opacity = '0'; document.body.appendChild(ta); ta.select(); document.execCommand('copy'); ta.remove() }
    flash('logmsg', 'Copied')
  } catch (e) { flash('logmsg', 'Could not copy') }
}
$('clearlog').onclick = () => { S.logLines = []; $('logbox').textContent = 'Cleared. New lines show up here.'; flash('logmsg', 'Cleared'); drawSteps() }

req('/app/accounts').then(gotAccounts).catch(e => { $('acctlist').textContent = e.message })
req('/app/notify').then(gotNotify).catch(() => {})
loadSettings()
refresh(); setInterval(refresh, 5000)
pollSignin(); setInterval(pollSignin, 2000)
`

const PAGE = `<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Microsoft Rewards</title><style>${STYLE}</style></head><body>${BODY}<script>${CLIENT}</script></body></html>`
