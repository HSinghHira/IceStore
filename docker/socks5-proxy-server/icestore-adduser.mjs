// IceStore helper: add a proxy user without the interactive prompt.
// Usage: node scripts/icestore-adduser.mjs <username> (password on stdin)
// Prints "exists" and does nothing when the user is already there.
import { hash } from 'bcrypt'
import redis from '../services/redis.js'
import { REDIS } from '../services/constants.js'

const username = process.argv[2]
let password = ''
for await (const chunk of process.stdin) password += chunk
if (!username || !password) {
  console.error('usage: icestore-adduser.mjs <username> < password')
  process.exit(2)
}
if (await redis.hGet(REDIS.AUTH_USER_KEY, username)) {
  console.log('exists')
} else {
  await redis.hSet(REDIS.AUTH_USER_KEY, username, await hash(password, 10))
  console.log('created')
}
process.exit(0)
