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
        if (path.startsWith('/api/')) return send(res, 401, 'application/json', '{"error":"sign in"}')
        return send(res, 200, 'text/html; charset=utf-8', loginPage(url.searchParams.has('wrong')))
    }

    if (path === '/' || path === '/index.html') return send(res, 200, 'text/html; charset=utf-8', PAGE)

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
<div class="card"><h2>Points</h2><div id="points" class="mut">Loading...</div></div>
<div class="card"><h2>Next run</h2><div id="next" class="mut">Loading...</div></div>
<div class="card"><h2>Recent runs</h2><div id="runs" class="mut">Loading...</div></div>
<div class="card"><h2>Log</h2><pre id="log" class="mut">Loading...</pre></div>
<p class="mut" style="font-size:13px">Settings (accounts, daily time) are changed in the app settings in ZimaOS. Microsoft does not allow bots: use it at your own risk.</p>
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
    return 'Microsoft asked for a code sent to your email, which the bot cannot read. In the app settings, fill in ACCOUNT_1_PASSWORD and ACCOUNT_1_TOTP_SECRET (your authenticator secret), then press Run now.'
  if (/OTP|TOTP|2FA|authenticator/i.test(e))
    return 'Microsoft asked for an authenticator code. Fill in ACCOUNT_1_TOTP_SECRET in the app settings, then press Run now.'
  if (/PASSWORD/i.test(e))
    return 'Microsoft asked for your password. Check ACCOUNT_1_PASSWORD in the app settings.'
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
refresh(); setInterval(refresh, 5000)
</script></body></html>`
