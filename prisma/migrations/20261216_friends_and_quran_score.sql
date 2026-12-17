-- ============================================================
-- Migration: Friends + Quran leaderboard
-- Date: 2026-12-16
-- Description: Adds User.friendCode, the Friendship table (friend
--   requests by code) and the QuranScore table (one row per user with
--   today's and all-time Quran totals reported by the phone).
--   Idempotent: this schema was first applied with `prisma db push`,
--   so every statement is safe to re-run.
-- ============================================================

BEGIN;

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '30s';

ALTER TABLE "User" ADD COLUMN IF NOT EXISTS "friendCode" TEXT;
CREATE UNIQUE INDEX IF NOT EXISTS "User_friendCode_key" ON "User"("friendCode");
CREATE INDEX IF NOT EXISTS "User_friendCode_idx" ON "User"("friendCode");

CREATE TABLE IF NOT EXISTS "Friendship" (
  "id"          TEXT NOT NULL,
  "requesterId" TEXT NOT NULL,
  "addresseeId" TEXT NOT NULL,
  "status"      TEXT NOT NULL DEFAULT 'PENDING',
  "createdAt"   TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt"   TIMESTAMP(3) NOT NULL,
  CONSTRAINT "Friendship_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "Friendship_requesterId_fkey" FOREIGN KEY ("requesterId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "Friendship_addresseeId_fkey" FOREIGN KEY ("addresseeId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE UNIQUE INDEX IF NOT EXISTS "Friendship_requesterId_addresseeId_key" ON "Friendship"("requesterId", "addresseeId");
CREATE INDEX IF NOT EXISTS "Friendship_addresseeId_idx" ON "Friendship"("addresseeId");
CREATE INDEX IF NOT EXISTS "Friendship_requesterId_idx" ON "Friendship"("requesterId");
CREATE INDEX IF NOT EXISTS "Friendship_status_idx" ON "Friendship"("status");

CREATE TABLE IF NOT EXISTS "QuranScore" (
  "id"           TEXT NOT NULL,
  "userId"       TEXT NOT NULL,
  "todayDate"    TEXT,
  "todayVerses"  INTEGER NOT NULL DEFAULT 0,
  "todayHasanat" INTEGER NOT NULL DEFAULT 0,
  "todaySeconds" INTEGER NOT NULL DEFAULT 0,
  "allVerses"    INTEGER NOT NULL DEFAULT 0,
  "allHasanat"   INTEGER NOT NULL DEFAULT 0,
  "allSeconds"   INTEGER NOT NULL DEFAULT 0,
  "updatedAt"    TIMESTAMP(3) NOT NULL,
  CONSTRAINT "QuranScore_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "QuranScore_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE UNIQUE INDEX IF NOT EXISTS "QuranScore_userId_key" ON "QuranScore"("userId");
CREATE INDEX IF NOT EXISTS "QuranScore_allHasanat_idx" ON "QuranScore"("allHasanat");
CREATE INDEX IF NOT EXISTS "QuranScore_todayDate_todayHasanat_idx" ON "QuranScore"("todayDate", "todayHasanat");

DO $$
BEGIN
  IF to_regclass('public."Friendship"') IS NULL THEN
    RAISE EXCEPTION 'Verification failed: Friendship table missing';
  END IF;
  IF to_regclass('public."QuranScore"') IS NULL THEN
    RAISE EXCEPTION 'Verification failed: QuranScore table missing';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'User' AND column_name = 'friendCode'
  ) THEN
    RAISE EXCEPTION 'Verification failed: User.friendCode missing';
  END IF;
  RAISE NOTICE 'Verification passed: friends + quran score schema present.';
END $$;

COMMIT;
