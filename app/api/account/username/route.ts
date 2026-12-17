import { NextRequest, NextResponse } from "next/server";
import { Prisma } from "@prisma/client";
import { prisma } from "@/lib/db";
import { getCurrentUser } from "@/lib/auth";
import { checkRateLimit } from "@/lib/rate-limit";

const USERNAME_RE = /^[a-z0-9_]{3,20}$/;
const DISPLAY_NAME_MAX = 40;

// Names that could be mistaken for staff or the app itself.
const RESERVED = new Set([
  "you",
  "guest",
  "admin",
  "administrator",
  "moderator",
  "mod",
  "support",
  "help",
  "staff",
  "official",
  "seerah",
  "quran",
  "null",
  "undefined",
]);

/**
 * Collapses whitespace, strips control characters and trims. Returns null for
 * an empty result (meaning "no display name").
 */
function cleanDisplayName(raw: string): string | null {
  const cleaned = raw
    .replace(/\p{Cc}/gu, " ")
    .replace(/\s+/g, " ")
    .trim();
  return cleaned === "" ? null : cleaned;
}

/**
 * GET /api/account/username
 * Returns { username: string | null, displayName: string | null }.
 *
 * POST /api/account/username
 * Body: { username: string, displayName?: string }
 *
 * Claims a unique, case-insensitive leaderboard username
 * ([a-z0-9_], 3-20 chars, stored lowercase) and optionally sets a public,
 * non-unique display name (max 40 chars; empty clears it, omitted leaves it
 * unchanged). Works for guests too: the account stays anonymous. Both can be
 * changed later (rate limited). The account's real name (`fullName`) is never
 * touched or exposed here.
 *
 * 400 bad body, 409 taken, 422 invalid/reserved, 429 too many changes.
 */
export async function GET() {
  const user = await getCurrentUser();
  if (!user) {
    return NextResponse.json({ error: "Unauthorized" }, { status: 401 });
  }
  const row = await prisma.user.findUnique({
    where: { id: user.id },
    select: { username: true, displayName: true },
  });
  return NextResponse.json({
    username: row?.username ?? null,
    displayName: row?.displayName ?? null,
  });
}

export async function POST(request: NextRequest) {
  const user = await getCurrentUser();
  if (!user) {
    return NextResponse.json({ error: "Unauthorized" }, { status: 401 });
  }

  let body: unknown;
  try {
    body = await request.json();
  } catch {
    return NextResponse.json({ error: "Invalid JSON" }, { status: 400 });
  }

  const { username, displayName } = (body ?? {}) as Record<string, unknown>;
  if (typeof username !== "string" || !username.trim()) {
    return NextResponse.json({ error: "username is required" }, { status: 400 });
  }

  const normalised = username.trim().toLowerCase();
  if (!USERNAME_RE.test(normalised) || RESERVED.has(normalised)) {
    return NextResponse.json(
      { error: "Invalid username. Use 3-20 letters, numbers or underscores." },
      { status: 422 },
    );
  }

  // undefined = leave as is, null = clear, string = set
  let nextDisplayName: string | null | undefined;
  if (displayName === undefined) {
    nextDisplayName = undefined;
  } else if (typeof displayName === "string") {
    nextDisplayName = cleanDisplayName(displayName);
    if (nextDisplayName !== null && [...nextDisplayName].length > DISPLAY_NAME_MAX) {
      return NextResponse.json(
        { error: `Name must be at most ${DISPLAY_NAME_MAX} characters` },
        { status: 422 },
      );
    }
  } else {
    return NextResponse.json({ error: "Invalid name" }, { status: 400 });
  }

  const rl = await checkRateLimit(`username:${user.id}`, 10, 24 * 60 * 60 * 1000);
  if (!rl.allowed) {
    return NextResponse.json(
      { error: "Too many username changes. Please try again later." },
      { status: 429, headers: { "Retry-After": String(rl.retryAfterSeconds ?? 3600) } },
    );
  }

  const current = await prisma.user.findUnique({
    where: { id: user.id },
    select: { username: true, displayName: true },
  });

  const usernameChanged = current?.username !== normalised;
  const displayNameChanged =
    nextDisplayName !== undefined && nextDisplayName !== (current?.displayName ?? null);

  if (!usernameChanged && !displayNameChanged) {
    return NextResponse.json({
      success: true,
      username: normalised,
      displayName: current?.displayName ?? null,
    });
  }

  if (usernameChanged) {
    const taken = await prisma.user.findUnique({
      where: { username: normalised },
      select: { id: true },
    });
    if (taken) {
      return NextResponse.json({ error: "That username is taken" }, { status: 409 });
    }
  }

  try {
    await prisma.user.update({
      where: { id: user.id },
      data: {
        username: normalised,
        ...(nextDisplayName !== undefined ? { displayName: nextDisplayName } : {}),
        updatedAt: new Date(),
      },
    });
  } catch (err) {
    // Someone claimed it between the check and the write.
    if (err instanceof Prisma.PrismaClientKnownRequestError && err.code === "P2002") {
      return NextResponse.json({ error: "That username is taken" }, { status: 409 });
    }
    throw err;
  }

  return NextResponse.json({
    success: true,
    username: normalised,
    displayName: nextDisplayName === undefined ? (current?.displayName ?? null) : nextDisplayName,
  });
}
