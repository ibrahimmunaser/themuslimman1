import { NextRequest, NextResponse } from "next/server";
import { prisma } from "@/lib/db";
import { getCurrentUser } from "@/lib/auth";
import { checkRateLimit } from "@/lib/rate-limit";

// Hasanat is Arabic letters x 10 (see QuranProgressService.hasanatForText).
// The Quran has roughly 330,000 letters, so one full reading is about
// 3.3 million hasanat. Rounded up for the extra letters in repeated
// Bismillahs and other counting differences.
const MAX_HASANAT_PER_READING = 3_500_000;

// A phone that has never synced may arrive with a lot of history on it, so
// the very first upload gets room for many full readings. It is still far
// below the Postgres INTEGER limit (2.1 billion), which would otherwise throw.
const MAX_FIRST_SYNC_HASANAT = MAX_HASANAT_PER_READING * 20;

const MAX_COUNTER = 1_000_000_000;

function isCount(value: unknown): value is number {
  return Number.isInteger(value) && (value as number) >= 0 && (value as number) <= MAX_COUNTER;
}

/**
 * POST /api/quran/score
 *
 * Body: {
 *   todayDate:    string  // "yyyy-MM-dd" from the phone's local calendar
 *   todayVerses, todayHasanat, todaySeconds: number
 *   allVerses,   allHasanat,   allSeconds:   number
 * }
 *
 * The phone sends absolute totals, never increments, so a retry cannot
 * double a score. Trust rule for this version: the phone still reports the
 * score and the server only refuses the obvious mistakes:
 *   - same-day totals never go down (the higher value is kept)
 *   - all-time totals never go down
 *   - one sync cannot add more hasanat than a full reading of the Quran
 *   - no negative or non-integer numbers
 */
export async function POST(request: NextRequest) {
  const user = await getCurrentUser();
  if (!user) {
    return NextResponse.json({ error: "Unauthorized" }, { status: 401 });
  }

  const rl = await checkRateLimit(`quran-score:${user.id}`, 60, 60 * 60 * 1000);
  if (!rl.allowed) {
    return NextResponse.json(
      { error: "Too many updates. Please try again later." },
      { status: 429, headers: { "Retry-After": String(rl.retryAfterSeconds ?? 60) } },
    );
  }

  let body: unknown;
  try {
    body = await request.json();
  } catch {
    return NextResponse.json({ error: "Invalid JSON" }, { status: 400 });
  }

  const b = (body ?? {}) as Record<string, unknown>;
  const { todayDate, todayVerses, todayHasanat, todaySeconds, allVerses, allHasanat, allSeconds } = b;

  if (
    typeof todayDate !== "string" ||
    !/^\d{4}-\d{2}-\d{2}$/.test(todayDate) ||
    !isCount(todayVerses) ||
    !isCount(todayHasanat) ||
    !isCount(todaySeconds) ||
    !isCount(allVerses) ||
    !isCount(allHasanat) ||
    !isCount(allSeconds)
  ) {
    return NextResponse.json({ error: "Invalid payload" }, { status: 400 });
  }

  if (todayHasanat > MAX_HASANAT_PER_READING) {
    return NextResponse.json({ error: "Score exceeds maximum plausible value" }, { status: 422 });
  }

  const existing = await prisma.quranScore.findUnique({ where: { userId: user.id } });

  if (!existing) {
    if (allHasanat > MAX_FIRST_SYNC_HASANAT) {
      return NextResponse.json({ error: "Score exceeds maximum plausible value" }, { status: 422 });
    }
    await prisma.quranScore.create({
      data: {
        id: crypto.randomUUID(),
        userId: user.id,
        todayDate,
        todayVerses,
        todayHasanat,
        todaySeconds,
        allVerses,
        allHasanat,
        allSeconds,
      },
    });
    return NextResponse.json({ success: true });
  }

  // A single sync may not add more than one full reading of the Quran.
  if (allHasanat - existing.allHasanat > MAX_HASANAT_PER_READING) {
    return NextResponse.json({ error: "Score exceeds maximum plausible value" }, { status: 422 });
  }

  const isSameDay = existing.todayDate === todayDate;

  await prisma.quranScore.update({
    where: { userId: user.id },
    data: {
      todayDate,
      todayVerses: isSameDay ? Math.max(existing.todayVerses, todayVerses) : todayVerses,
      todayHasanat: isSameDay ? Math.max(existing.todayHasanat, todayHasanat) : todayHasanat,
      todaySeconds: isSameDay ? Math.max(existing.todaySeconds, todaySeconds) : todaySeconds,
      allVerses: Math.max(existing.allVerses, allVerses),
      allHasanat: Math.max(existing.allHasanat, allHasanat),
      allSeconds: Math.max(existing.allSeconds, allSeconds),
    },
  });

  return NextResponse.json({ success: true });
}
