-- IceStore: Prisma's table for the rate limits has no default for "events";
-- upstream's rate-limit function inserts rows without it. Same as upstream's
-- 002_rate_limiting.sql, which would set it if it made the table itself.
ALTER TABLE "RateLimitState" ALTER COLUMN "events" SET DEFAULT '{}';
UPDATE "RateLimitState" SET "events" = '{}' WHERE "events" IS NULL;
