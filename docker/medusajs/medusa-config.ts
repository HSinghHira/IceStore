import { loadEnv, defineConfig } from '@medusajs/framework/utils'

loadEnv(process.env.NODE_ENV || 'development', process.cwd())

// IceStore: upstream's starter config, plus Redis and COOKIE_SECURE (the
// sign-in cookie is https-only only when it is "true").
module.exports = defineConfig({
  projectConfig: {
    databaseUrl: process.env.DATABASE_URL,
    redisUrl: process.env.REDIS_URL,
    http: {
      storeCors: process.env.STORE_CORS!,
      adminCors: process.env.ADMIN_CORS!,
      authCors: process.env.AUTH_CORS!,
      jwtSecret: process.env.JWT_SECRET!,
      cookieSecret: process.env.COOKIE_SECRET!,
    },
    cookieOptions: {
      secure: process.env.COOKIE_SECURE === 'true',
      sameSite: 'lax',
    },
  },
  admin: {
    backendUrl: '/',
  },
})
