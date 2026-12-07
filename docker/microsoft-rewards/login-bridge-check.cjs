// Build-time check (Dockerfile): every upstream function login-bridge.cjs
// patches must still exist, so an upstream rename fails the build instead of
// silently turning the page's code and phone-approval help off.
'use strict'
const base = '/usr/src/microsoft-rewards-script/dist/browser/auth/'
const fns = (obj, names) => obj && names.every(k => typeof obj[k] === 'function')

const need = {
    '../../logging/Logger.js': m => fns(m.Logger && m.Logger.prototype, ['write']),
    '../../session/SessionStore.js': m => fns(m, ['saveResolvedRegion', 'loadSession', 'saveFingerprint']),
    'methods/LoginUtils.js': m => fns(m, ['promptInput', 'canPromptForInput']),
    'Login.js': m => fns(m.Login && m.Login.prototype, ['handleState', 'classifySignInMethod', 'getSignInMethodOptions']),
    'methods/GetACodeLogin.js': m => fns(m.CodeLogin && m.CodeLogin.prototype, ['handle', 'findEmailVerificationInput']),
    'methods/PasswordlessLogin.js': m =>
        fns(m.PasswordlessLogin && m.PasswordlessLogin.prototype, ['handle', 'getDisplayedNumber'])
}

for (const [file, ok] of Object.entries(need)) {
    if (!ok(require(base + file))) {
        console.error(`login bridge: upstream changed ${file}; update login-bridge.cjs`)
        process.exit(1)
    }
}
console.log('login bridge: upstream sign-in code matches')
