-- ============================================================
-- Migration: Optional public display name for the leaderboards
-- Date: 2026-12-17
-- Description: Adds User.displayName, a nullable, non-unique public name
--   shown beside the unique username. Kept separate from fullName so the
--   account's real name is never exposed on a public board.
--   Idempotent: safe to re-run.
-- ============================================================

BEGIN;

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '30s';

ALTER TABLE "User" ADD COLUMN IF NOT EXISTS "displayName" TEXT;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'User_displayName_length_check'
  ) THEN
    ALTER TABLE "User"
      ADD CONSTRAINT "User_displayName_length_check"
      CHECK ("displayName" IS NULL OR char_length("displayName") BETWEEN 1 AND 40);
  END IF;
END $$;

COMMIT;
