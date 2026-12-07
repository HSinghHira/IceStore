// IceStore: sign-in help from the dashboard page.
//
// Upstream asks for one-time codes (email, text message) only on an
// interactive terminal, which a container never has, and shows the
// Microsoft Authenticator number only in its log. This bridge lets the
// page do both:
//
//   - promptInput(): instead of reading a terminal, writes the question to
//     /run/icestore/prompts/<id>.json and waits for the page to write
//     <id>.answer. canPromptForInput() is then true, so upstream's email-code
//     and text-code paths run.
//   - Microsoft Authenticator: the number to tap is written to
//     /run/icestore/prompts/approve.json while the bot waits for approval.
//   - Per-account sign-in choice from the page (accounts-env.cjs fills
//     globalThis.__icestoreMethods): "phone" prefers Authenticator approval,
//     "sms" a code by text message, "email" a code by email; "auto" leaves
//     upstream's own order (password, Authenticator, email code).
//   - Every question says which browser signs in: the desktop one, or the
//     phone one (mobile searches and app points), which upstream signs in
//     separately and so asks again.
//   - Kept sign-ins on the first run: with geoLocale "auto" upstream saves the
//     first sign-in with a bare language ("en"), learns the country later
//     ("en-NZ") and then throws the saved sign-in away on the next run because
//     the locale changed. When the country is learned, the saved browser
//     identity is moved to the full locale, so the next run keeps it.
//
// Upstream's compiled modules are patched as they load (Module._extensions),
// so load order is untouched. The Dockerfile checks at build time that every
// function patched here still exists, so an upstream rename fails the build
// instead of silently dropping the bridge.
'use strict'
const fs = require('node:fs')
const path = require('node:path')
const crypto = require('node:crypto')
const Module = require('node:module')

const DIR = process.env.ICESTORE_PROMPT_DIR || '/run/icestore/prompts'
const MIN_WAIT_SECONDS = 180

const current = { email: null, mobile: false, smsTile: true }
const methodFor = email => (globalThis.__icestoreMethods || {})[String(email || '').toLowerCase()] || 'auto'

function writeJson(file, data) {
    fs.mkdirSync(DIR, { recursive: true, mode: 0o700 })
    const tmp = `${file}.${process.pid}.tmp`
    fs.writeFileSync(tmp, JSON.stringify(data), { mode: 0o600 })
    fs.renameSync(tmp, file)
}

function kindOf(question) {
    if (/last 4 digits/i.test(question)) return 'phone-digits'
    if (/email address/i.test(question)) return 'email-address'
    if (/code/i.test(question)) return 'code'
    return 'text'
}

// Replacement for upstream's promptInput(options), same contract: resolves
// the trimmed (and transformed) answer, or null on timeout / failed validate.
function promptInput({ question, timeoutSeconds = 60, validate, transform }) {
    const seconds = Math.max(Number(timeoutSeconds) || 60, MIN_WAIT_SECONDS)
    const id = crypto.randomBytes(8).toString('hex')
    const file = path.join(DIR, `${id}.json`)
    const answerFile = path.join(DIR, `${id}.answer`)
    const method = methodFor(current.email)
    try {
        writeJson(file, {
            id,
            kind: kindOf(question),
            question: String(question).replace(/\s*\(waiting \d+s\):\s*$/, '').trim(),
            account: current.email,
            device: current.mobile ? 'mobile' : 'desktop',
            via: method === 'sms' ? 'sms' : method === 'email' ? 'email' : null,
            createdAt: Date.now(),
            expiresAt: Date.now() + seconds * 1000
        })
    } catch (e) {
        console.error(`[icestore] could not show the question on the page: ${e.message}`)
        return Promise.resolve(null)
    }
    const shown = String(question).replace(/\(waiting \d+s\)/, `(waiting ${seconds}s)`)
    console.log(`[icestore] Waiting for an answer on the app's page (${current.mobile ? 'phone' : 'desktop'} browser sign-in): ${shown}`)

    return new Promise(resolve => {
        const done = value => {
            clearInterval(timer)
            for (const f of [file, answerFile]) fs.rmSync(f, { force: true })
            resolve(value)
        }
        const deadline = Date.now() + seconds * 1000
        const timer = setInterval(() => {
            let answer = null
            try {
                answer = fs.readFileSync(answerFile, 'utf8')
            } catch {
                if (Date.now() > deadline) done(null)
                return
            }
            let value = answer.trim()
            if (transform) value = transform(value)
            done(validate && !validate(value) ? null : value)
        }, 1000)
    })
}

function patchLoginUtils(exp) {
    exp.canPromptForInput = () => true
    exp.promptInput = promptInput
}

// Text-message tiles: Microsoft's picker marks them like the email tile
// (picker_verify_email) but for SMS; the label shows a masked phone number.
function looksLikeSms(option) {
    const sig = String(option.signature || '')
    const label = String(option.label || '')
    return /picker_verify_sms|\bsms\b|phone[\s_-]*(?:otp|sms|text)/.test(sig) ||
        (/\*{2,}\s*\d{2}\b/.test(label) && !/@/.test(label))
}

function patchLogin(exp) {
    const proto = exp.Login && exp.Login.prototype
    if (!proto) return

    // Remember whose sign-in this is, for the page and the method choice.
    const handleState = proto.handleState
    proto.handleState = function (snapshot, page, account) {
        current.email = account && account.email
        current.mobile = !!(this.bot && this.bot.isMobile)
        if (current.account !== current.email) { current.account = current.email; current.smsTile = true }
        const method = methodFor(current.email)
        // "Enter code" page: upstream backs away from it to avoid email-code
        // loops; with a code method chosen, ask for the code on the page.
        if (snapshot && snapshot.state === 'OTP_CODE_ENTRY' && (method === 'sms' || method === 'email') && this.codeLogin) {
            return this.codeLogin.handle(page).then(() => true)
        }
        return handleState.call(this, snapshot, page, account)
    }

    // Is there a text-message tile at all? Without one (no phone number on
    // the account) "sms" falls back to an email code instead of failing.
    const options = proto.getSignInMethodOptions
    proto.getSignInMethodOptions = async function (page) {
        const list = await options.call(this, page)
        const tiles = Array.isArray(list) ? list : []
        current.smsTile = tiles.some(o => looksLikeSms(o) && classify.call(this, o) === 'UNKNOWN')
        if (methodFor(current.email) === 'sms' && tiles.length && !current.smsTile)
            console.log(`[icestore] ${current.email}: Microsoft offers no text-message option for this account; using an email code instead`)
        return list
    }

    // Steer upstream's "Sign in another way" choice by the account's method.
    const classify = proto.classifySignInMethod
    proto.classifySignInMethod = function (option) {
        const type = classify.call(this, option)
        const method = methodFor(current.email)
        const sms = type === 'UNKNOWN' && looksLikeSms(option)
        if (method === 'sms' && !current.smsTile) return type === 'PASSWORD' || type === 'AUTHENTICATOR' ? 'UNKNOWN' : type
        if (method === 'sms') return sms ? 'EMAIL' : type === 'EMAIL' || type === 'PASSWORD' || type === 'AUTHENTICATOR' ? 'UNKNOWN' : type
        if (method === 'email') return type === 'PASSWORD' || type === 'AUTHENTICATOR' ? 'UNKNOWN' : type
        if (method === 'phone') return type === 'PASSWORD' ? 'UNKNOWN' : type
        return type
    }
}

// Text message: before it sends the code Microsoft may ask for the last 4
// digits of the phone number ("We'll text a code to *******12 ... enter the
// last 4 digits"). Ask for them on the page, then let upstream ask for the
// code. Upstream's own step only knows the email version of that question.
const CODE_INPUT = '[data-testid="codeInputWrapper"] input, input[data-testid="codeInputWrapper"], input#otc-confirmation-input, input[name="otc"]'
const PHONE_PROOF_INPUT = 'input#proof-confirmation-phone-input, input#proof-confirmation-email-input, input[data-testid="proof-confirmation"], [data-testid="proof-confirmation"] input, input[name="iProofPhone"], input#iProofPhone'
const sleep = ms => new Promise(r => setTimeout(r, ms))

async function visible(page, selector) {
    const loc = page.locator(`:is(${selector}):visible`).first()
    return (await loc.isVisible().catch(() => false)) ? loc : null
}

async function confirmPhone(page) {
    // Wait for either the "last 4 digits" field or the code field.
    for (let i = 0; i < 30; i++) {
        if (await visible(page, CODE_INPUT)) return
        if (await visible(page, PHONE_PROOF_INPUT)) break
        await sleep(500)
    }
    for (let attempt = 1; attempt <= 5; attempt++) {
        const input = await visible(page, PHONE_PROOF_INPUT)
        if (!input) return
        const text = await page.locator('body').innerText().catch(() => '')
        const hint = (/[*•x·]{2,}[\s-]*(\d{2,4})/i.exec(text) || [])[1]
        const digits = await promptInput({
            question: `Enter the last 4 digits of the phone number${hint ? ` ending in ${hint}` : ''} that Microsoft should text the code to`,
            timeoutSeconds: 60,
            validate: v => /^\d{4}$/.test(v),
            transform: v => v.replace(/\D/g, '')
        })
        if (!digits) {
            console.log(`[icestore] ${current.email}: no valid last 4 digits (attempt ${attempt}/5)`)
            continue
        }
        await input.fill(digits)
        await input.press('Enter')
        for (let i = 0; i < 30; i++) {
            await sleep(500)
            if (await visible(page, CODE_INPUT)) {
                console.log(`[icestore] ${current.email}: phone number confirmed, Microsoft is texting the code`)
                return
            }
        }
        console.log(`[icestore] ${current.email}: Microsoft did not accept those digits (attempt ${attempt}/5)`)
    }
    throw new Error('The last 4 digits of the phone number were not answered or not accepted')
}

function patchCodeLogin(exp) {
    const proto = exp.CodeLogin && exp.CodeLogin.prototype
    if (!proto) return
    const find = proto.findEmailVerificationInput
    proto.findEmailVerificationInput = async function (page) {
        if (methodFor(current.email) === 'sms' && current.smsTile) {
            await confirmPhone(page)
            return null
        }
        return find.call(this, page)
    }
}

function patchPasswordless(exp) {
    const proto = exp.PasswordlessLogin && exp.PasswordlessLogin.prototype
    if (!proto) return
    const approveFile = path.join(DIR, 'approve.json')
    const getNumber = proto.getDisplayedNumber
    proto.getDisplayedNumber = async function (page) {
        const number = await getNumber.call(this, page)
        try {
            writeJson(approveFile, {
                kind: 'approve',
                number: number || null,
                account: current.email,
                device: current.mobile ? 'mobile' : 'desktop',
                createdAt: Date.now(),
                expiresAt: Date.now() + (Number(this.approvalTimeoutSeconds) || 60) * 1000 + 10000
            })
        } catch {}
        return number
    }
    const handle = proto.handle
    proto.handle = async function (page) {
        // Upstream waits 60 seconds; give people time to see it on the page.
        if (!(Number(this.approvalTimeoutSeconds) >= MIN_WAIT_SECONDS)) this.approvalTimeoutSeconds = MIN_WAIT_SECONDS
        try {
            return await handle.call(this, page)
        } finally {
            fs.rmSync(approveFile, { force: true })
        }
    }
}

// Move a saved fingerprint from a bare language ("en") to the account's full
// locale ("en-NZ"), as upstream would have made it had it known the country:
// navigator.language(s) and the Accept-Language header.
function relocaleFingerprint(fp, region) {
    const nav = fp && fp.fingerprint && fp.fingerprint.navigator
    if (!nav || typeof nav.language !== 'string') return false
    let tag
    try {
        tag = new Intl.Locale(nav.language)
    } catch {
        return false
    }
    if (tag.region) return false
    const locale = new Intl.Locale(tag.toString(), { region }).toString()
    const language = tag.language
    nav.language = locale
    nav.languages = [locale, language]
    const header = Object.keys(fp.headers || {}).find(k => k.toLowerCase() === 'accept-language')
    if (header) fp.headers[header] = `${locale},${language};q=0.9`
    return true
}

function patchSessionStore(exp) {
    const save = exp.saveResolvedRegion
    exp.saveResolvedRegion = function (sessionPath, email, region) {
        const result = save.apply(this, arguments)
        for (const isMobile of [false, true]) {
            const which = isMobile ? 'phone' : 'desktop'
            try {
                const session = exp.loadSession(sessionPath, email, isMobile)
                const fp = session && session.fingerprint
                if (fp && relocaleFingerprint(fp, region)) {
                    exp.saveFingerprint(sessionPath, email, isMobile, fp)
                    console.log(`[icestore] ${email}: the saved ${which} sign-in now uses ${fp.fingerprint.navigator.language}, so the next run keeps it`)
                }
            } catch (e) {
                console.error(`[icestore] could not update the saved ${which} browser locale: ${e.message}`)
            }
        }
        return result
    }
}

const PATCHES = {
    '/dist/session/SessionStore.js': patchSessionStore,
    '/dist/browser/auth/methods/LoginUtils.js': patchLoginUtils,
    '/dist/browser/auth/Login.js': patchLogin,
    '/dist/browser/auth/methods/GetACodeLogin.js': patchCodeLogin,
    '/dist/browser/auth/methods/PasswordlessLogin.js': patchPasswordless
}

const load = Module._extensions['.js']
Module._extensions['.js'] = function (mod, filename) {
    load(mod, filename)
    const p = filename.replace(/\\/g, '/')
    for (const [suffix, patch] of Object.entries(PATCHES)) {
        if (p.endsWith(suffix)) {
            try {
                patch(mod.exports)
            } catch (e) {
                console.error(`[icestore] login bridge: could not patch ${suffix}: ${e.message}`)
            }
        }
    }
}

module.exports = { PATCHES, promptInput, looksLikeSms, relocaleFingerprint }
