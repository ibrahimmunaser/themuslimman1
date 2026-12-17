-- ============================================================
-- Migration: Unique leaderboard username
-- Date: 2026-12-17
-- Description: Adds User.username, a nullable, unique, lowercase handle
--   shown on the Quran leaderboards instead of the (non-unique) full name.
--   Idempotent: safe to re-run.
-- ============================================================

BEGIN;

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '30s';

ALTER TABLE "User" ADD COLUMN IF NOT EXISTS "username" TEXT;
CREATE UNIQUE INDEX IF NOT EXISTS "User_username_key" ON "User"("username");

-- Usernames are stored lowercase so the unique index is case-insensitive.
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'User_username_format_check'
  ) THEN
    ALTER TABLE "User"
      ADD CONSTRAINT "User_username_format_check"
      CHECK ("username" IS NULL OR "username" ~ '^[a-z0-9_]{3,20}$');
  END IF;
END $$;

COMMIT;
