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

const current = { email: null }
const methodFor = email => (globalThis.__icestoreMethods || {})[String(email || '').toLowerCase()] || 'auto'

function writeJson(file, data) {
    fs.mkdirSync(DIR, { recursive: true, mode: 0o700 })
    const tmp = `${file}.${process.pid}.tmp`
    fs.writeFileSync(tmp, JSON.stringify(data), { mode: 0o600 })
    fs.renameSync(tmp, file)
}

function kindOf(question) {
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
            via: method === 'sms' ? 'sms' : method === 'email' ? 'email' : null,
            createdAt: Date.now(),
            expiresAt: Date.now() + seconds * 1000
        })
    } catch (e) {
        console.error(`[icestore] could not show the question on the page: ${e.message}`)
        return Promise.resolve(null)
    }
    console.log(`[icestore] Waiting for an answer on the app's page: ${question}`)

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
        const method = methodFor(current.email)
        // "Enter code" page: upstream backs away from it to avoid email-code
        // loops; with a code method chosen, ask for the code on the page.
        if (snapshot && snapshot.state === 'OTP_CODE_ENTRY' && (method === 'sms' || method === 'email') && this.codeLogin) {
            return this.codeLogin.handle(page).then(() => true)
        }
        return handleState.call(this, snapshot, page, account)
    }

    // Steer upstream's "Sign in another way" choice by the account's method.
    const classify = proto.classifySignInMethod
    proto.classifySignInMethod = function (option) {
        const type = classify.call(this, option)
        const method = methodFor(current.email)
        const sms = type === 'UNKNOWN' && looksLikeSms(option)
        if (method === 'sms') return sms ? 'EMAIL' : type === 'EMAIL' || type === 'PASSWORD' || type === 'AUTHENTICATOR' ? 'UNKNOWN' : type
        if (method === 'email') return type === 'PASSWORD' || type === 'AUTHENTICATOR' ? 'UNKNOWN' : type
        if (method === 'phone') return type === 'PASSWORD' ? 'UNKNOWN' : type
        return type
    }
}

function patchCodeLogin(exp) {
    const proto = exp.CodeLogin && exp.CodeLogin.prototype
    if (!proto) return
    // With text messages Microsoft sends the code once the tile is picked;
    // there is no "type your email" step to answer.
    const find = proto.findEmailVerificationInput
    proto.findEmailVerificationInput = function (page) {
        if (methodFor(current.email) === 'sms') return Promise.resolve(null)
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

const PATCHES = {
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

module.exports = { PATCHES, promptInput, looksLikeSms }
