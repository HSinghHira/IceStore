// IceStore dashboard for Microsoft-Rewards-Script.
//
// A small web page on port 8080 (published as 7145) so people never deal with
// the Control API or its token: sign in with one password, see whether a run
// is going, the points per account, recent runs and the log, and press
// "Run now" or "Stop". The page talks to this server; this server talks to
// the Control API on 127.0.0.1:3010 with the token, which never leaves the
// container. Only the read endpoints below and start/stop are passed on.
//
// Env (set by icestore-init): DASHBOARD_PASSWORD, API_TOKEN, API_PORT,
// DASHBOARD_PORT (8080).
import http from 'node:http'
import crypto from 'node:crypto'
import fs from 'node:fs'

const PORT = Number(process.env.DASHBOARD_PORT || 8080)
const API = `http://127.0.0.1:${process.env.API_PORT || 3010}`
const TOKEN = process.env.API_TOKEN || ''
const PASSWORD = process.env.DASHBOARD_PASSWORD || ''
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

async function callApi(method, path, search = '') {
    const r = await fetch(API + path + search, {
        method,
        headers: {
            ...(TOKEN ? { Authorization: `Bearer ${TOKEN}` } : {}),
            ...(method === 'POST' ? { 'Content-Type': 'application/json' } : {})
        },
        body: method === 'POST' ? '{}' : undefined,
        signal: AbortSignal.timeout(10000)
    })
    return { status: r.status, text: await r.text() }
}

// ---- Microsoft accounts, typed in on the page --------------------------
// Kept in config/.icestore-accounts.json (root only, 0600) and handed to the
// bot by accounts-env.mjs at the start of every run. Passwords and
// authenticator secrets are never sent back to the browser: the page only
// learns whether they are set. A blank password or secret on edit keeps the
// saved one.
const ACCOUNTS_FILE =
    process.env.ICESTORE_ACCOUNTS_FILE || '/usr/src/microsoft-rewards-script/config/.icestore-accounts.json'

function loadAccounts() {
    try {
        const list = JSON.parse(fs.readFileSync(ACCOUNTS_FILE, 'utf8')).accounts
        return Array.isArray(list) ? list.filter(a => a && a.email) : []
    } catch {
        return []
    }
}

function saveAccounts(list) {
    const tmp = ACCOUNTS_FILE + '.tmp'
    fs.writeFileSync(tmp, JSON.stringify({ accounts: list }, null, 2) + '\n', { mode: 0o600 })
    fs.renameSync(tmp, ACCOUNTS_FILE)
}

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
        send(res, 200, 'application/json', JSON.stringify({
            accounts: loadAccounts().map(a => ({
                email: a.email,
                hasPassword: !!a.password,
                hasTotp: !!a.totp,
                recovery: a.recovery || '',
                method: a.method || 'auto'
            })),
            fromSettings: settingsAccounts()
        }))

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
        const method = ['auto', 'phone', 'sms', 'email'].includes(body.method) ? body.method : 'auto'
        const i = m ? Number(m[1]) : -1
        if (m && !list[i]) throw new Error('That account is not there any more. Reload the page.')
        if (list.some((a, j) => j !== i && a.email.toLowerCase() === email.toLowerCase()))
            throw new Error('That account is already on the list.')
        const old = m ? list[i] : {}
        const next = {
            email,
            password: body.password ? String(body.password) : body.clearPassword ? '' : old.password || '',
            totp: totp || (body.clearTotp ? '' : old.totp || ''),
            recovery,
            method
        }
        if (m) list[i] = next
        else list.push(next)
        saveAccounts(list)
        return view()
    }

    return send(res, 404, 'application/json', '{"error":"not found"}')
}

// ---- Questions from the bot while it signs in (login-bridge.cjs) ---------
// The bot writes <id>.json (a code to type, an email to confirm) and
// approve.json (the Microsoft Authenticator number) to PROMPT_DIR and waits;
// the page shows them and writes <id>.answer.
const PROMPT_DIR = process.env.ICESTORE_PROMPT_DIR || '/run/icestore/prompts'

function openPrompts() {
    let names = []
    try {
        names = fs.readdirSync(PROMPT_DIR).filter(n => n.endsWith('.json'))
    } catch {
        return []
    }
    const now = Date.now()
    return names
        .map(n => {
            try {
                return JSON.parse(fs.readFileSync(`${PROMPT_DIR}/${n}`, 'utf8'))
            } catch {
                return null
            }
        })
        .filter(p => p && p.expiresAt > now)
        .sort((a, b) => a.createdAt - b.createdAt)
        .map(p => ({ ...p, secondsLeft: Math.max(0, Math.round((p.expiresAt - now) / 1000)) }))
}

async function promptsRoute(req, res, path) {
    if (req.method === 'GET' && path === '/app/prompts')
        return send(res, 200, 'application/json', JSON.stringify({ prompts: openPrompts() }))
    const m = /^\/app\/prompts\/([a-f0-9]{16})$/.exec(path)
    if (req.method === 'POST' && m) {
        if (!openPrompts().some(p => p.id === m[1])) throw new Error('That question has expired. Press Run now to try again.')
        const answer = String(JSON.parse((await readBody(req)) || '{}').answer || '').trim()
        if (!answer || answer.length > 200) throw new Error('Type the answer first.')
        const tmp = `${PROMPT_DIR}/${m[1]}.answer.tmp`
        fs.writeFileSync(tmp, answer, { mode: 0o600 })
        fs.renameSync(tmp, `${PROMPT_DIR}/${m[1]}.answer`)
        return send(res, 200, 'application/json', '{"ok":true}')
    }
    return send(res, 404, 'application/json', '{"error":"not found"}')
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
        if (path.startsWith('/api/') || path.startsWith('/app/')) return send(res, 401, 'application/json', '{"error":"sign in"}')
        return send(res, 200, 'text/html; charset=utf-8', loginPage(url.searchParams.has('wrong')))
    }

    if (path === '/' || path === '/index.html') return send(res, 200, 'text/html; charset=utf-8', PAGE)

    if (path === '/app/prompts' || path.startsWith('/app/prompts/')) {
        if (req.method !== 'GET' && req.headers['x-requested-with'] !== 'dashboard')
            return send(res, 403, 'application/json', '{"error":"forbidden"}')
        try {
            return await promptsRoute(req, res, path)
        } catch (e) {
            return send(res, 400, 'application/json', JSON.stringify({ error: e.message }))
        }
    }

    if (path === '/app/accounts' || path.startsWith('/app/accounts/')) {
        if (req.method !== 'GET' && req.headers['x-requested-with'] !== 'dashboard')
            return send(res, 403, 'application/json', '{"error":"forbidden"}')
        try {
            return await accountsRoute(req, res, path)
        } catch (e) {
            return send(res, 400, 'application/json', JSON.stringify({ error: e.message }))
        }
    }

    if (path.startsWith('/api/')) {
        const apiPath = path.slice(4)
        const ok = (req.method === 'GET' && READS.has(apiPath)) || (req.method === 'POST' && WRITES.has(apiPath))
        if (!ok) return send(res, 404, 'application/json', '{"error":"not found"}')
        // CSRF: the page sends this header; a form on another site can't.
        if (req.method === 'POST' && req.headers['x-requested-with'] !== 'dashboard')
            return send(res, 403, 'application/json', '{"error":"forbidden"}')
        try {
            const search = apiPath === '/logs' || apiPath === '/history' ? url.search : ''
            const r = await callApi(req.method, apiPath, search)
            return send(res, r.status, 'application/json', r.text)
        } catch {
            return send(res, 502, 'application/json', '{"error":"The bot is still starting. Try again in a moment."}')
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

const STYLE = `
:root{color-scheme:light dark;--bg:#f5f6f8;--card:#fff;--fg:#1d2330;--mut:#6b7280;--line:#e5e7eb;--acc:#0b6bcb;--ok:#15803d;--bad:#b91c1c;--warn:#b45309}
@media (prefers-color-scheme:dark){:root{--bg:#0f1218;--card:#181c24;--fg:#e6e8ec;--mut:#9aa3b2;--line:#2a303b;--acc:#4ea1f3;--ok:#4ade80;--bad:#f87171;--warn:#fbbf24}}
*{box-sizing:border-box}body{margin:0;font:15px/1.5 system-ui,-apple-system,Segoe UI,Roboto,sans-serif;background:var(--bg);color:var(--fg)}
main{max-width:980px;margin:0 auto;padding:20px}h1{font-size:20px;margin:0}h2{font-size:15px;margin:0 0 10px;color:var(--mut);font-weight:600;text-transform:uppercase;letter-spacing:.04em}
.card{background:var(--card);border:1px solid var(--line);border-radius:12px;padding:16px;margin-top:16px}
.top{display:flex;align-items:center;gap:12px;flex-wrap:wrap}.top .sp{flex:1}
button,.btn{font:inherit;border:1px solid var(--line);background:var(--card);color:var(--fg);padding:8px 14px;border-radius:8px;cursor:pointer;text-decoration:none}
button.main{background:var(--acc);border-color:var(--acc);color:#fff;font-weight:600}button:disabled{opacity:.5;cursor:default}
.pill{display:inline-block;padding:2px 10px;border-radius:999px;font-weight:600;font-size:13px;border:1px solid currentColor}
.ok{color:var(--ok)}.bad{color:var(--bad)}.warn{color:var(--warn)}.mut{color:var(--mut)}
table{width:100%;border-collapse:collapse}td,th{text-align:left;padding:6px 8px;border-bottom:1px solid var(--line)}th{color:var(--mut);font-weight:600;font-size:13px}
.num{text-align:right;font-variant-numeric:tabular-nums}
#log{font:12.5px/1.45 ui-monospace,Consolas,monospace;max-height:420px;overflow:auto;white-space:pre-wrap;word-break:break-word;margin:0}
.msg{margin-top:8px;min-height:1.5em}
label{display:block;margin:10px 0 4px;font-weight:600;font-size:14px}.hint{font-size:13px;color:var(--mut);margin:2px 0 0}
input.f{width:100%;font:inherit;padding:9px 10px;border-radius:8px;border:1px solid var(--line);background:var(--bg);color:var(--fg)}
.grid{display:grid;grid-template-columns:1fr 1fr;gap:0 16px}@media (max-width:640px){.grid{grid-template-columns:1fr}}
.row{display:flex;gap:8px;align-items:center;flex-wrap:wrap;margin-top:12px}details summary{cursor:pointer;color:var(--acc)}
.call{border-color:var(--acc)}
#ask{display:none;border:2px solid var(--warn)}#ask h2{color:var(--warn)}.bignum{font-size:56px;font-weight:700;letter-spacing:.04em;margin:6px 0}
select.f{width:100%;font:inherit;padding:9px 10px;border-radius:8px;border:1px solid var(--line);background:var(--bg);color:var(--fg)}
`

function loginPage(wrong) {
    return `<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Microsoft Rewards - sign in</title><style>${STYLE}</style></head><body><main style="max-width:420px">
<div class="card"><h1>Microsoft Rewards</h1>
<p class="mut">Type the password from the app's logs (the box marked CREDENTIALS).</p>
<form method="post" action="/login"><input name="password" type="password" autofocus required autocomplete="current-password"
style="width:100%;font:inherit;padding:10px;border-radius:8px;border:1px solid var(--line);background:var(--bg);color:var(--fg)">
<p><button class="main" style="width:100%">Sign in</button></p></form>
${wrong ? '<p class="bad">That password is not right. Try again.</p>' : ''}
</div></main></body></html>`
}

const PAGE = `<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Microsoft Rewards</title><style>${STYLE}</style></head><body><main>
<div class="top"><h1>Microsoft Rewards</h1><span id="state" class="pill mut">...</span><span class="sp"></span>
<button id="run" class="main">Run now</button><button id="stop">Stop</button><a class="btn" href="/logout">Sign out</a></div>
<div id="msg" class="msg mut"></div>
<div class="card" id="ask"><h2>The bot needs you</h2><div id="askbody"></div></div>
<div class="card call" id="acctcard"><h2>Microsoft accounts</h2>
<div id="acctlist" class="mut">Loading...</div>
<form id="acctform" autocomplete="off">
<h3 id="formtitle" style="font-size:16px;margin:16px 0 0">Add an account</h3>
<div class="grid">
<div style="grid-column:1/-1"><label for="f_method">How should the bot sign in?</label>
<select class="f" id="f_method">
<option value="auto">Automatic: password and authenticator key (recommended, no help needed)</option>
<option value="phone">Approve on my phone (Microsoft Authenticator app)</option>
<option value="sms">Code by text message (I type it on this page)</option>
<option value="email">Code by email (I type it on this page)</option>
</select><p class="hint" id="methodhint"></p></div>
<div><label for="f_email">Microsoft email</label><input class="f" id="f_email" type="email" required placeholder="you@outlook.com"></div>
<div><label for="f_password">Password</label><input class="f" id="f_password" type="password" autocomplete="new-password">
<p class="hint" id="pwhint">The password you use at account.microsoft.com.</p></div>
<div><label for="f_totp">Authenticator key</label><input class="f" id="f_totp" type="text" spellcheck="false" placeholder="like ABCD EFGH IJKL MNOP">
<p class="hint" id="totphint">So the bot can sign in without your phone. Strongly recommended.</p></div>
<div><label for="f_recovery">Recovery email <span class="mut">(optional)</span></label><input class="f" id="f_recovery" type="email">
<p class="hint">Only if Microsoft asks to confirm it.</p></div>
</div>
<details style="margin-top:12px"><summary>How do I get the authenticator key?</summary><ol class="hint" style="margin-top:8px">
<li>Open account.microsoft.com/security in your browser and sign in.</li>
<li>Choose <b>Advanced security options</b>. Make sure the account has a password.</li>
<li>Under <b>Ways to prove who you are</b>, choose <b>Add a new way to sign in or verify</b>, then <b>Use an app</b>.</li>
<li>Choose <b>Set up a different authenticator app</b>, then <b>I can't scan the bar code</b>.</li>
<li>Copy the secret key it shows into the box above. Also add it to your own authenticator app, then finish the steps there.</li>
</ol></details>
<div class="row"><button class="main" id="savebtn">Save account</button><button type="button" id="cancelbtn" style="display:none">Cancel</button>
<span id="acctmsg" class="mut"></span></div>
<p class="hint">Saved on your server only, in the app's config folder. Used from the next run; press Run now to try it.</p>
</form></div>
<div class="card"><h2>Points</h2><div id="points" class="mut">Loading...</div></div>
<div class="card"><h2>Next run</h2><div id="next" class="mut">Loading...</div></div>
<div class="card"><h2>Recent runs</h2><div id="runs" class="mut">Loading...</div></div>
<div class="card"><h2>Log</h2><pre id="log" class="mut">Loading...</pre></div>
<p class="mut" style="font-size:13px">Other settings (like the daily time) are changed in the app settings in ZimaOS. Microsoft does not allow bots: use it at your own risk.</p>
</main><script>
const $ = id => document.getElementById(id)
const el = (tag, text, cls) => { const e = document.createElement(tag); if (text != null) e.textContent = text; if (cls) e.className = cls; return e }
const num = v => typeof v === 'number' ? v.toLocaleString() : '-'
const when = v => { if (!v) return '-'; const d = new Date(v); return isNaN(d) ? String(v) : d.toLocaleString() }
async function api(path, method = 'GET') {
  const r = await fetch('/api' + path, { method, headers: method === 'POST' ? { 'X-Requested-With': 'dashboard' } : {} })
  if (r.status === 401) { location.reload(); throw new Error('signed out') }
  let body = {}; try { body = await r.json() } catch {}
  if (!r.ok) throw new Error(body.error || ('Error ' + r.status))
  return body
}
function table(head, rows) {
  const t = el('table'), tr = el('tr')
  head.forEach(([h, n]) => tr.appendChild(el('th', h, n ? 'num' : '')))
  t.appendChild(tr)
  rows.forEach(r => { const row = el('tr'); r.forEach(([v, cls]) => row.appendChild(el('td', v, cls || ''))); t.appendChild(row) })
  return t
}
// Plain-words help for the sign-in problems people hit most.
function explain(err) {
  const e = String(err || '')
  if (/EMAIL_VERIFICATION|email.?code|verify your email/i.test(e))
    return 'Microsoft asked for a code sent to your email. Under Microsoft accounts, press Change and either add your password and authenticator key, or pick "Code by email" and type the code here when the page asks. Then press Run now.'
  if (/OTP|TOTP|2FA|authenticator/i.test(e))
    return 'Microsoft asked for an authenticator code. Add your authenticator key under Microsoft accounts above, then press Run now.'
  if (/PASSWORD/i.test(e))
    return 'Microsoft asked for your password. Check the password under Microsoft accounts above.'
  if (/locked|suspend|ban/i.test(e))
    return 'Microsoft has locked or limited this account. Sign in at rewards.microsoft.com in your own browser to see why.'
  return 'Problem: ' + e.slice(0, 160)
}
function fill(id, node) { const box = $(id); box.className = ''; box.replaceChildren(node) }
let running = false, lastLog = null, logLines = []
async function refresh() {
  try {
    const s = await api('/status')
    running = s.state && s.state !== 'idle'
    const st = $('state')
    st.textContent = running ? 'Running' : 'Waiting for the next run'
    st.className = 'pill ' + (running ? 'warn' : 'ok')
    $('run').disabled = running; $('stop').disabled = !running
  } catch (e) { $('state').textContent = 'Starting...'; $('state').className = 'pill mut' }
  try {
    const [p, h] = await Promise.all([api('/points'), api('/history?limit=10')])
    const runs = h.runs || []
    const live = (p.accounts && p.accounts.length) ? p.accounts.map(a => ({
      email: a.email, balance: a.finalPoints ?? (a.live && a.live.balance), got: a.collectedPoints ?? (a.live && a.live.gained), ok: a.success, err: a.error
    })) : ((runs[0] && runs[0].accounts) || []).map(a => ({ email: a.email, balance: a.currentBalance, got: a.collected, ok: a.success, err: a.error }))
    if (live.length) {
      fill('points', table([['Account'], ['Points now', 1], ['Earned last run', 1], ['Result']],
        live.map(a => [[a.email], [num(a.balance), 'num'], [num(a.got), 'num'],
          [a.ok === false ? (a.err ? explain(a.err) : 'Problem') : a.ok ? 'OK' : '-', a.ok === false ? 'bad' : a.ok ? 'ok' : 'mut']])))
    } else { $('points').textContent = 'No points yet. They show up after the first run.' }
    if (runs.length) {
      fill('runs', table([['Started'], ['Finished'], ['Result'], ['Points earned', 1]],
        runs.map(r => [[when(r.startedAt)], [when(r.endedAt)],
          [r.status || '-', r.status === 'completed' ? 'ok' : (r.status === 'failed' || r.status === 'partial') ? 'bad' : 'mut'],
          [num(r.collected), 'num']])))
    } else { $('runs').textContent = 'No finished runs yet.' }
  } catch (e) { $('points').textContent = e.message }
  try {
    const sc = await api('/schedule')
    const s = sc.schedule || sc
    const parts = []
    if (s.enabled === false) parts.push('Daily runs are off.')
    else if (s.cron) {
      const m = /^(\\d{1,2})\\s+(\\d{1,2})\\s+\\*\\s+\\*\\s+\\*$/.exec(s.cron.trim())
      const at = m ? 'Every day at ' + m[2].padStart(2, '0') + ':' + m[1].padStart(2, '0') : 'On the schedule "' + s.cron + '"'
      parts.push(at + ' (' + (s.timezone || 'your time zone') + '), after a short random wait.')
    }
    if (s.nextRun || s.nextRunAt) parts.push('Next: ' + when(s.nextRun || s.nextRunAt))
    $('next').textContent = parts.join(' ') || 'Set by CRON_SCHEDULE in the app settings.'
    $('next').className = ''
  } catch (e) { $('next').textContent = 'Set by CRON_SCHEDULE in the app settings.' }
  try {
    const q = lastLog == null ? '?limit=200' : '?limit=200&afterId=' + lastLog
    const l = await api('/logs' + q)
    const rows = l.logs || []
    if (lastLog != null && typeof l.latestLogId === 'number' && l.latestLogId < lastLog) { logLines = []; lastLog = null }
    rows.forEach(r => {
      const who = r.user ? '[' + r.user + '] ' : ''
      const title = r.title ? r.title + ': ' : ''
      logLines.push(new Date(r.ts || r.receivedAt || Date.now()).toLocaleTimeString() + '  ' + who + title + (r.message ?? r.raw ?? ''))
      if (typeof r.id === 'number') lastLog = r.id
    })
    logLines = logLines.slice(-400)
    const box = $('log'), atEnd = box.scrollTop + box.clientHeight >= box.scrollHeight - 20
    box.className = ''; box.textContent = logLines.length ? logLines.join('\\n') : 'Nothing in the log yet.'
    if (atEnd || rows.length === logLines.length) box.scrollTop = box.scrollHeight
  } catch (e) {}
}
async function act(path, text) {
  $('msg').textContent = text; $('msg').className = 'msg mut'
  try { await api(path, 'POST'); $('msg').textContent = text + ' Done.' }
  catch (e) { $('msg').textContent = e.message; $('msg').className = 'msg bad' }
  setTimeout(refresh, 800)
}
$('run').onclick = () => act('/start', 'Starting a run...')
$('stop').onclick = () => { if (confirm('Stop the run that is going now?')) act('/stop', 'Stopping...') }

let accts = [], editing = -1
function resetForm() {
  editing = -1; $('acctform').reset(); methodChanged(); $('formtitle').textContent = 'Add an account'
  $('pwhint').textContent = 'The password you use at account.microsoft.com.'
  $('totphint').textContent = 'So the bot can sign in without your phone. Strongly recommended.'
  $('cancelbtn').style.display = 'none'
}
function drawAccounts(d) {
  accts = d.accounts || []
  const box = $('acctlist'); box.className = ''; box.replaceChildren()
  if (!accts.length) {
    if ((d.fromSettings || []).length) {
      box.appendChild(el('p', 'Right now the bot uses the account set in the app settings: ' + d.fromSettings.join(', ') + '. Add it here to manage it on this page; accounts here replace the app settings.', 'mut'))
    } else {
      box.appendChild(el('p', 'Add your Microsoft account below to get started.', 'warn'))
    }
    return
  }
  const t = table([['Account'], ['Sign-in'], ['Password'], ['Authenticator'], ['']], [])
  accts.forEach((a, i) => {
    const row = el('tr')
    row.appendChild(el('td', a.email))
    row.appendChild(el('td', METHOD_TEXT[a.method] || 'Automatic'))
    row.appendChild(el('td', a.hasPassword ? 'Saved' : 'None', a.hasPassword ? 'ok' : (a.method && a.method !== 'auto') ? 'mut' : 'warn'))
    row.appendChild(el('td', a.hasTotp ? 'Saved' : 'None', a.hasTotp ? 'ok' : (a.method && a.method !== 'auto') ? 'mut' : 'warn'))
    const td = el('td'); td.style.textAlign = 'right'
    const ch = el('button', 'Change'); ch.type = 'button'; ch.onclick = () => {
      editing = i; $('formtitle').textContent = 'Change ' + a.email
      $('f_email').value = a.email; $('f_method').value = a.method || 'auto'; methodChanged(); $('f_recovery').value = a.recovery || ''; $('f_password').value = ''; $('f_totp').value = ''
      $('pwhint').textContent = a.hasPassword ? 'Saved. Leave empty to keep it.' : 'The password you use at account.microsoft.com.'
      $('totphint').textContent = a.hasTotp ? 'Saved. Leave empty to keep it.' : 'So the bot can sign in without your phone. Strongly recommended.'
      $('cancelbtn').style.display = ''; $('f_email').focus()
    }
    const rm = el('button', 'Remove'); rm.type = 'button'; rm.style.marginLeft = '6px'; rm.onclick = async () => {
      if (!confirm('Remove ' + a.email + ' from the bot?')) return
      try { drawAccounts(await acctCall('DELETE', '/' + i)); resetForm() } catch (e) { $('acctmsg').textContent = e.message; $('acctmsg').className = 'bad' }
    }
    td.append(ch, rm); row.appendChild(td); t.appendChild(row)
  })
  box.appendChild(t)
}
async function acctCall(method, suffix, body) {
  const r = await fetch('/app/accounts' + (suffix || ''), { method, headers: { 'X-Requested-With': 'dashboard', 'Content-Type': 'application/json' }, body: body ? JSON.stringify(body) : undefined })
  if (r.status === 401) { location.reload(); throw new Error('signed out') }
  let d = {}; try { d = await r.json() } catch {}
  if (!r.ok) throw new Error(d.error || ('Error ' + r.status))
  return d
}
$('acctform').onsubmit = async ev => {
  ev.preventDefault()
  const body = { method: $('f_method').value, email: $('f_email').value, password: $('f_password').value, totp: $('f_totp').value, recovery: $('f_recovery').value }
  $('acctmsg').textContent = 'Saving...'; $('acctmsg').className = 'mut'
  try {
    drawAccounts(await acctCall('POST', editing >= 0 ? '/' + editing : '', body)); resetForm()
    $('acctmsg').textContent = 'Saved. Press Run now to sign in and collect points.'; $('acctmsg').className = 'ok'
  } catch (e) { $('acctmsg').textContent = e.message; $('acctmsg').className = 'bad' }
}
$('cancelbtn').onclick = () => { resetForm(); $('acctmsg').textContent = '' }
acctCall('GET').then(drawAccounts).catch(e => { $('acctlist').textContent = e.message })

const METHOD_TEXT = { auto: 'Automatic', phone: 'Approve on phone', sms: 'Text message code', email: 'Email code' }
const METHOD_HINT = {
  auto: 'The bot signs in by itself with your password and authenticator key. Nobody needs to be there.',
  phone: 'When the bot signs in, this page shows a number. Tap the same number in the Microsoft Authenticator app on your phone. Password is optional.',
  sms: 'Microsoft texts a code to your phone. This page asks for it; type it in within 3 minutes. Password is optional.',
  email: 'Microsoft emails a code. This page asks for it; type it in within 3 minutes. Password is optional.'
}
function methodChanged() {
  const m = $('f_method').value
  $('methodhint').textContent = METHOD_HINT[m] || ''
  $('f_totp').closest('div').style.display = m === 'auto' ? '' : 'none'
}
$('f_method').onchange = methodChanged; methodChanged()
async function pollAsk() {
  let d
  try {
    const r = await fetch('/app/prompts'); if (r.status === 401) return
    d = await r.json()
  } catch { return }
  const list = d.prompts || [], card = $('ask'), body = $('askbody')
  if (!list.length) { card.style.display = 'none'; body.replaceChildren(); return }
  card.style.display = 'block'
  const keep = document.activeElement && document.activeElement.dataset && document.activeElement.dataset.pid
  const ids = list.map(p => p.id || 'approve').join(',')
  if (body.dataset.ids === ids) {
    list.forEach(p => { const t = document.getElementById('left_' + (p.id || 'approve')); if (t) t.textContent = p.secondsLeft + ' seconds left' })
    return
  }
  body.dataset.ids = ids; body.replaceChildren()
  list.forEach(p => {
    const box = el('div'); box.style.marginBottom = '14px'
    const who = p.account ? ' for ' + p.account : ''
    if (p.device === 'mobile') box.appendChild(el('p', 'Phone browser sign-in: the bot signs in a second time as a phone, for mobile searches and app points. Answer this one too.', 'mut'))
    if (p.kind === 'approve') {
      box.appendChild(el('p', 'Open the Microsoft Authenticator app on your phone and approve the sign-in' + who + '.'))
      if (p.number) { box.appendChild(el('p', 'Tap this number:', 'mut')); box.appendChild(el('div', p.number, 'bignum')) }
      else box.appendChild(el('p', 'If it shows numbers, pick the one on the sign-in request.', 'mut'))
    } else {
      let q = p.kind === 'email-address'
        ? 'Microsoft wants to send a code' + who + '. Type the full email address it hints at:'
        : p.kind === 'phone-digits' ? 'Microsoft wants to text a code' + who + '. Type the last 4 digits of the phone number it hints at:'
        : p.via === 'sms' ? 'Type the code Microsoft sent to your phone by text message' + who + ':'
        : p.via === 'email' ? 'Type the code Microsoft sent to your email' + who + ':'
        : 'Microsoft sent a code' + who + ' (by email or text message). Type it here:'
      box.appendChild(el('p', q))
      box.appendChild(el('p', p.question, 'hint'))
      const f = el('form'); f.className = 'row'
      const inp = el('input'); inp.className = 'f'; inp.style.maxWidth = '280px'; inp.dataset.pid = p.id
      if (p.kind === 'phone-digits') { inp.inputMode = 'numeric'; inp.placeholder = 'last 4 digits' } else if (p.kind === 'code') { inp.inputMode = 'numeric'; inp.autocomplete = 'one-time-code'; inp.placeholder = '6-digit code' } else { inp.type = 'email' }
      const b = el('button', 'Send'); b.className = 'main'
      const msg = el('span', '', 'mut')
      f.append(inp, b, msg)
      f.onsubmit = async ev => {
        ev.preventDefault(); b.disabled = true; msg.textContent = 'Sending...'
        try {
          const r = await fetch('/app/prompts/' + p.id, { method: 'POST', headers: { 'X-Requested-With': 'dashboard', 'Content-Type': 'application/json' }, body: JSON.stringify({ answer: inp.value }) })
          const j = await r.json().catch(() => ({}))
          if (!r.ok) throw new Error(j.error || 'Error ' + r.status)
          msg.textContent = 'Sent. Watch the log below.'; msg.className = 'ok'
        } catch (e) { msg.textContent = e.message; msg.className = 'bad'; b.disabled = false }
      }
      box.appendChild(f)
      if (keep === p.id) setTimeout(() => inp.focus(), 0)
    }
    const left = el('p', p.secondsLeft + ' seconds left', 'hint'); left.id = 'left_' + (p.id || 'approve')
    box.appendChild(left)
    body.appendChild(box)
  })
}
pollAsk(); setInterval(pollAsk, 2000)
refresh(); setInterval(refresh, 5000)
</script></body></html>`
