import { NextRequest, NextResponse } from "next/server";
import { prisma } from "@/lib/db";
import { getCurrentUser } from "@/lib/auth";

const TOP_N = 100;

/** What other people see: display name, else username, else account name. */
function publicName(u: {
  username: string | null;
  displayName: string | null;
  fullName: string;
}): string {
  return u.displayName ?? u.username ?? u.fullName;
}

/**
 * GET /api/quran/leaderboard?scope=friends|global&period=today|all[&date=yyyy-MM-dd]
 *
 * Returns ranked rows: { rank, userId, name, username, hasanat, verses, isYou }
 *
 * `date` is the caller's local calendar day, sent by the phone. "Today"
 * boards only count rows whose stored day equals it. Without it the
 * caller's last synced day is used.
 *
 * "global" today  – top 100 users whose todayDate matches that day.
 * "global" all    – top 100 by allHasanat.
 * "friends" today – your accepted friends + you, sorted by today hasanat.
 * "friends" all   – your accepted friends + you, sorted by allHasanat.
 *
 * Rows carry `name` (the public display name, else the username) and
 * `username` (unique, null only for a friend who has not picked one). Users
 * without a username are omitted from "global" but always appear in their own
 * "friends" list as "You". A friend with neither a display name nor a
 * username falls back to their account name.
 * Everyone also requires a real account (email + password), not a device-only
 * guest, so a username can be recovered after a reinstall.
 * Every response also carries `myUsername`, `myDisplayName` (null until the
 * caller sets them) and `isGuest` (true while the account has no email).
 */
export async function GET(request: NextRequest) {
  const user = await getCurrentUser();
  if (!user) {
    return NextResponse.json({ error: "Unauthorized" }, { status: 401 });
  }

  const { searchParams } = new URL(request.url);
  const scope = searchParams.get("scope") ?? "global";
  const period = searchParams.get("period") ?? "all";
  const dateParam = searchParams.get("date");

  if (!["friends", "global"].includes(scope) || !["today", "all"].includes(period)) {
    return NextResponse.json({ error: "Invalid params" }, { status: 400 });
  }
  if (dateParam !== null && !/^\d{4}-\d{2}-\d{2}$/.test(dateParam)) {
    return NextResponse.json({ error: "Invalid params" }, { status: 400 });
  }
  // "Today" is the caller's local day, sent by the phone. Without it, fall
  // back to the last day the caller synced.
  const clientToday = dateParam;
  // Someone without a username is left off Everyone, including the
  // "your own row" fallback below. They still see themselves in Friends.
  const me = await prisma.user.findUnique({
    where: { id: user.id },
    select: { username: true, displayName: true },
  });
  const myUsername = me?.username ?? null;
  const myDisplayName = me?.displayName ?? null;
  const isGuest = user.isAnonymous === true;
  const callerIsNamed = myUsername !== null && !isGuest;

  if (scope === "friends") {
    // Collect accepted friend user IDs
    const friendships = await prisma.friendship.findMany({
      where: {
        status: "ACCEPTED",
        OR: [{ requesterId: user.id }, { addresseeId: user.id }],
      },
      select: { requesterId: true, addresseeId: true },
    });

    const friendIds = friendships.map((f) =>
      f.requesterId === user.id ? f.addresseeId : f.requesterId,
    );

    // Always include the caller
    const allIds = [...new Set([...friendIds, user.id])];

    const scores = await prisma.quranScore.findMany({
      where: { userId: { in: allIds } },
      include: { user: { select: { username: true, displayName: true, fullName: true } } },
    });

    const callerScore = scores.find((s) => s.userId === user.id);

    const refDate = clientToday ?? callerScore?.todayDate ?? null;

    const rows = scores.map((s) => {
      const isToday = period === "today" && s.todayDate === refDate;
      return {
        userId: s.userId,
        name: s.userId === user.id ? "You" : publicName(s.user),
        username: s.user.username,
        hasanat: period === "today" ? (isToday ? s.todayHasanat : 0) : s.allHasanat,
        verses: period === "today" ? (isToday ? s.todayVerses : 0) : s.allVerses,
        isYou: s.userId === user.id,
      };
    });

    // Add "You" placeholder if caller has no score row yet
    if (!callerScore) {
      rows.push({
        userId: user.id,
        name: "You",
        username: myUsername,
        hasanat: 0,
        verses: 0,
        isYou: true,
      });
    }

    rows.sort((a, b) => b.hasanat - a.hasanat || b.verses - a.verses);

    const ranked = rows.map((r, i) => ({ rank: i + 1, ...r }));
    return NextResponse.json({ rows: ranked, myUsername, myDisplayName, isGuest });
  }

  // --- global ---
  if (period === "all") {
    const scores = await prisma.quranScore.findMany({
      where: {
        allHasanat: { gt: 0 },
        // Only real accounts that picked a username appear on Everyone
        user: { username: { not: null }, isAnonymous: false },
      },
      orderBy: [{ allHasanat: "desc" }, { allVerses: "desc" }],
      take: TOP_N,
      include: { user: { select: { username: true, displayName: true, fullName: true } } },
    });

    const rows = scores.map((s, i) => ({
      rank: i + 1,
      userId: s.userId,
      name: s.userId === user.id ? "You" : publicName(s.user),
        username: s.user.username,
      hasanat: s.allHasanat,
      verses: s.allVerses,
      isYou: s.userId === user.id,
    }));

    // If the caller doesn't appear in the top 100, append their row unranked
    const callerInList = rows.some((r) => r.isYou);
    if (!callerInList && callerIsNamed) {
      const myScore = await prisma.quranScore.findUnique({ where: { userId: user.id } });
      if (myScore && myScore.allHasanat > 0) {
        rows.push({
          rank: TOP_N + 1,
          userId: user.id,
          name: "You",
          username: myUsername,
          hasanat: myScore.allHasanat,
          verses: myScore.allVerses,
          isYou: true,
        });
      }
    }

    return NextResponse.json({ rows, myUsername, myDisplayName, isGuest });
  }

  // global today
  const callerScore = await prisma.quranScore.findUnique({ where: { userId: user.id } });
  const refDate = clientToday ?? callerScore?.todayDate ?? null;

  if (!refDate) {
    // No day to rank — return empty today board
    return NextResponse.json({ rows: [], myUsername, myDisplayName, isGuest });
  }

  const scores = await prisma.quranScore.findMany({
    where: {
      todayDate: refDate,
      todayHasanat: { gt: 0 },
      user: { username: { not: null }, isAnonymous: false },
    },
    orderBy: [{ todayHasanat: "desc" }, { todayVerses: "desc" }],
    take: TOP_N,
    include: { user: { select: { username: true, displayName: true, fullName: true } } },
  });

  const rows = scores.map((s, i) => ({
    rank: i + 1,
    userId: s.userId,
    name: s.userId === user.id ? "You" : publicName(s.user),
        username: s.user.username,
    hasanat: s.todayHasanat,
    verses: s.todayVerses,
    isYou: s.userId === user.id,
  }));

  const callerInList = rows.some((r) => r.isYou);
  if (
    !callerInList &&
    callerIsNamed &&
    callerScore &&
    callerScore.todayDate === refDate &&
    callerScore.todayHasanat > 0
  ) {
    rows.push({
      rank: TOP_N + 1,
      userId: user.id,
      name: "You",
      username: myUsername,
      hasanat: callerScore.todayHasanat,
      verses: callerScore.todayVerses,
      isYou: true,
    });
  }

  return NextResponse.json({ rows, myUsername, myDisplayName, isGuest });
}
