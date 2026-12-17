/**
 * Friends & Quran leaderboard – API route tests
 *
 * Verifies:
 *  1. Entering a friend code creates a PENDING request
 *  2. Accepting a request sets status to ACCEPTED (both users are friends)
 *  3. A same-day score cannot decrease (server keeps the higher value)
 *  4. Someone without a username is omitted from the global Everyone board
 *  5. A stranger does not appear in Friends but does appear in Everyone
 *  6. Usernames are unique, lowercase and validated
 */

import { describe, it, expect, vi, beforeEach } from "vitest";

// ── mock auth ──────────────────────────────────────────────────────────────
vi.mock("@/lib/auth", () => ({
  getCurrentUser: vi.fn(),
}));

// ── mock prisma ────────────────────────────────────────────────────────────
vi.mock("@/lib/db", () => ({
  prisma: {
    user: {
      findUnique: vi.fn(),
      update: vi.fn(),
    },
    friendship: {
      findUnique: vi.fn(),
      findFirst: vi.fn(),
      findMany: vi.fn(),
      create: vi.fn(),
      update: vi.fn(),
    },
    quranScore: {
      findUnique: vi.fn(),
      create: vi.fn(),
      update: vi.fn(),
      findMany: vi.fn(),
    },
  },
}));

import { NextRequest } from "next/server";
import { getCurrentUser } from "@/lib/auth";
import { prisma } from "@/lib/db";
import { POST as postFriends, GET as getFriends } from "@/app/api/friends/route";
import { POST as respondFriends } from "@/app/api/friends/respond/route";
import { POST as postScore } from "@/app/api/quran/score/route";
import { GET as getLeaderboard } from "@/app/api/quran/leaderboard/route";
import { POST as postUsername, GET as getUsername } from "@/app/api/account/username/route";

// ── helpers ────────────────────────────────────────────────────────────────

function makeReq(body?: unknown, params?: Record<string, string>) {
  const url = new URL("http://localhost/api/test" + (params ? "?" + new URLSearchParams(params) : ""));
  return new NextRequest(url, {
    method: body ? "POST" : "GET",
    body: body ? JSON.stringify(body) : undefined,
    headers: { "content-type": "application/json" },
  });
}

const CALLER = { id: "user-a", fullName: "Alice", hasPaid: false, role: "student", isActive: true, planType: "individual", isAnonymous: false };
const OTHER  = { id: "user-b", fullName: "Bob",   hasPaid: false, role: "student", isActive: true, planType: "individual", isAnonymous: false };

/** The caller's own username row, as the leaderboard route looks it up. */
function callerHasUsername(username: string | null) {
  vi.mocked(prisma.user.findUnique).mockResolvedValue({ username } as never);
}

beforeEach(() => {
  vi.clearAllMocks();
});

// ═══════════════════════════════════════════════════════════════════════════
// 1. Entering a friend code creates a PENDING request
// ═══════════════════════════════════════════════════════════════════════════
describe("POST /api/friends – create pending request", () => {
  it("creates a Friendship row with status PENDING when the code exists", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(CALLER as never);
    vi.mocked(prisma.user.findUnique).mockResolvedValue({
      ...OTHER,
      friendCode: "SR-ABCDEF",
      email: "bob@example.com",
      passwordHash: null,
      emailVerified: false,
      verificationToken: null,
      passwordResetToken: null,
      passwordResetExpiry: null,
      lastLoginAt: null,
      profileImage: null,
      timezone: "UTC",
      createdAt: new Date(),
      updatedAt: new Date(),
      stripePaymentIntentId: null,
      verificationExpires: null,
      stripeCustomerId: null,
      hasSeenWelcomeTour: false,
      hasSeenArabicAnnouncement: false,
      hasSeenLanguagesAnnouncement: false,
    } as never);
    vi.mocked(prisma.friendship.findFirst).mockResolvedValue(null);
    vi.mocked(prisma.friendship.create).mockResolvedValue({} as never);

    const res = await postFriends(makeReq({ code: "SR-ABCDEF" }));
    const body = await res.json();

    expect(res.status).toBe(200);
    expect(body.success).toBe(true);
    expect(prisma.friendship.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({
          requesterId: CALLER.id,
          addresseeId: OTHER.id,
          status: "PENDING",
        }),
      }),
    );
  });

  it("refuses a device-only guest with account_required, before any lookup", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue({ ...CALLER, id: "guest-3", isAnonymous: true } as never);

    const res = await postFriends(makeReq({ code: "SR-ABCDEF" }));
    const body = await res.json();

    expect(res.status).toBe(403);
    expect(body.code).toBe("account_required");
    expect(prisma.friendship.create).not.toHaveBeenCalled();
  });

  it("returns 404 when the code does not exist", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(CALLER as never);
    vi.mocked(prisma.user.findUnique).mockResolvedValue(null);

    const res = await postFriends(makeReq({ code: "SR-XXXXXX" }));
    expect(res.status).toBe(404);
  });

  it("returns 401 when not authenticated", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(null);
    const res = await postFriends(makeReq({ code: "SR-ABCDEF" }));
    expect(res.status).toBe(401);
  });
});

// ═══════════════════════════════════════════════════════════════════════════
// 2. Accepting a request sets status to ACCEPTED
// ═══════════════════════════════════════════════════════════════════════════
describe("POST /api/friends/respond – accept", () => {
  it("updates the Friendship status to ACCEPTED when the addressee accepts", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(OTHER as never);
    vi.mocked(prisma.friendship.findUnique).mockResolvedValue({
      id: "friendship-1",
      requesterId: CALLER.id,
      addresseeId: OTHER.id,
      status: "PENDING",
      createdAt: new Date(),
      updatedAt: new Date(),
    } as never);
    vi.mocked(prisma.friendship.update).mockResolvedValue({} as never);

    const res = await respondFriends(
      makeReq({ friendshipId: "friendship-1", action: "accept" }),
    );
    const body = await res.json();

    expect(res.status).toBe(200);
    expect(body.status).toBe("ACCEPTED");
    expect(prisma.friendship.update).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({ status: "ACCEPTED" }),
      }),
    );
  });

  it("returns 403 when the requester tries to accept their own request", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(CALLER as never);
    vi.mocked(prisma.friendship.findUnique).mockResolvedValue({
      id: "friendship-1",
      requesterId: CALLER.id,
      addresseeId: OTHER.id,
      status: "PENDING",
      createdAt: new Date(),
      updatedAt: new Date(),
    } as never);

    const res = await respondFriends(
      makeReq({ friendshipId: "friendship-1", action: "accept" }),
    );
    expect(res.status).toBe(403);
  });
});

// ═══════════════════════════════════════════════════════════════════════════
// 3. A same-day score cannot decrease
// ═══════════════════════════════════════════════════════════════════════════
describe("POST /api/quran/score – same-day merge", () => {
  const TODAY = "2026-12-16";

  it("keeps the higher same-day hasanat when the server already has a higher value", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(CALLER as never);
    vi.mocked(prisma.quranScore.findUnique).mockResolvedValue({
      id: "score-1",
      userId: CALLER.id,
      todayDate: TODAY,
      todayVerses: 50,
      todayHasanat: 1000,
      todaySeconds: 300,
      allVerses: 500,
      allHasanat: 10000,
      allSeconds: 3000,
      updatedAt: new Date(),
    } as never);
    vi.mocked(prisma.quranScore.update).mockResolvedValue({} as never);

    // Client sends a lower today value (stale cache / retry)
    const res = await postScore(
      makeReq({
        todayDate: TODAY,
        todayVerses: 20,     // lower than stored 50
        todayHasanat: 400,   // lower than stored 1000
        todaySeconds: 100,
        allVerses: 480,
        allHasanat: 9500,
        allSeconds: 2800,
      }),
    );
    expect(res.status).toBe(200);

    // Should keep the higher stored values for today
    expect(prisma.quranScore.update).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({
          todayHasanat: 1000,  // max(1000, 400)
          todayVerses: 50,     // max(50, 20)
          allHasanat: 10000,   // max(10000, 9500)
        }),
      }),
    );
  });

  it("accepts a higher same-day value from the client", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(CALLER as never);
    vi.mocked(prisma.quranScore.findUnique).mockResolvedValue({
      id: "score-1",
      userId: CALLER.id,
      todayDate: TODAY,
      todayVerses: 10,
      todayHasanat: 200,
      todaySeconds: 60,
      allVerses: 100,
      allHasanat: 2000,
      allSeconds: 600,
      updatedAt: new Date(),
    } as never);
    vi.mocked(prisma.quranScore.update).mockResolvedValue({} as never);

    const res = await postScore(
      makeReq({
        todayDate: TODAY,
        todayVerses: 30,
        todayHasanat: 600,
        todaySeconds: 180,
        allVerses: 300,
        allHasanat: 6000,
        allSeconds: 1800,
      }),
    );
    expect(res.status).toBe(200);
    expect(prisma.quranScore.update).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({
          todayHasanat: 600,
          todayVerses: 30,
        }),
      }),
    );
  });

  it("rejects an obviously spoofed all-time hasanat", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(CALLER as never);
    vi.mocked(prisma.quranScore.findUnique).mockResolvedValue(null);

    const res = await postScore(
      makeReq({
        todayDate: TODAY,
        todayVerses: 1,
        todayHasanat: 1,
        todaySeconds: 1,
        allVerses: 1,
        allHasanat: 999_999_999, // way above cap
        allSeconds: 1,
      }),
    );
    expect(res.status).toBe(422);
  });
});

// ═══════════════════════════════════════════════════════════════════════════
// 4. A guest named "Guest" is omitted from Everyone
// ═══════════════════════════════════════════════════════════════════════════
describe("GET /api/quran/leaderboard?scope=global – Guest omission", () => {
  const guestScore = {
    id: "score-g",
    userId: "guest-1",
    todayDate: "2026-12-16",
    todayVerses: 5,
    todayHasanat: 100,
    todaySeconds: 60,
    allVerses: 50,
    allHasanat: 1000,
    allSeconds: 600,
    updatedAt: new Date(),
  };

  it("asks the database to leave out users with no username (all time)", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue({ ...CALLER, id: "guest-1", fullName: "Guest", isAnonymous: true } as never);
    callerHasUsername(null);
    vi.mocked(prisma.quranScore.findUnique).mockResolvedValue(guestScore as never);
    vi.mocked(prisma.quranScore.findMany).mockResolvedValue([] as never);

    const res = await getLeaderboard(makeReq(undefined, { scope: "global", period: "all" }));
    const body = await res.json();

    expect(res.status).toBe(200);
    expect(prisma.quranScore.findMany).toHaveBeenCalledWith(
      expect.objectContaining({
        where: expect.objectContaining({ user: { username: { not: null }, isAnonymous: false } }),
      }),
    );
    // Someone without a username never gets an Everyone row, not even their
    // own appended "You" row from the fallback path.
    expect(body.rows.find((r: { isYou: boolean }) => r.isYou)).toBeUndefined();
    expect(body.myUsername).toBeNull();
  });

  it("keeps a guest with a username off Everyone until they have an email account", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue({ ...CALLER, id: "guest-2", isAnonymous: true } as never);
    callerHasUsername("claimed_early");
    vi.mocked(prisma.quranScore.findUnique).mockResolvedValue({ ...guestScore, userId: "guest-2" } as never);
    vi.mocked(prisma.quranScore.findMany).mockResolvedValue([] as never);

    const res = await getLeaderboard(makeReq(undefined, { scope: "global", period: "all" }));
    const body = await res.json();

    // Their own "You" row is not appended, and the client is told to ask for an account.
    expect(body.rows.find((r: { isYou: boolean }) => r.isYou)).toBeUndefined();
    expect(body.isGuest).toBe(true);
    expect(body.myUsername).toBe("claimed_early");
  });

  it("applies the same username filter to the today board", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(CALLER as never);
    callerHasUsername("alice");
    vi.mocked(prisma.quranScore.findUnique).mockResolvedValue({ ...guestScore, userId: CALLER.id } as never);
    vi.mocked(prisma.quranScore.findMany).mockResolvedValue([] as never);

    await getLeaderboard(makeReq(undefined, { scope: "global", period: "today", date: "2026-12-16" }));

    expect(prisma.quranScore.findMany).toHaveBeenCalledWith(
      expect.objectContaining({
        where: expect.objectContaining({
          todayDate: "2026-12-16",
          user: { username: { not: null }, isAnonymous: false },
        }),
      }),
    );
  });
});

// ═══════════════════════════════════════════════════════════════════════════
// 5. A stranger is absent from Friends but appears on Everyone
// ═══════════════════════════════════════════════════════════════════════════
describe("GET /api/quran/leaderboard?scope=friends – stranger absent", () => {
  it("only includes accepted friends and the caller", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(CALLER as never);
    callerHasUsername("alice");
    // No accepted friendships
    vi.mocked(prisma.friendship.findMany).mockResolvedValue([] as never);
    // Only the caller's own score
    vi.mocked(prisma.quranScore.findMany).mockResolvedValue([
      {
        userId: CALLER.id,
        todayDate: "2026-12-16",
        todayHasanat: 100,
        todayVerses: 5,
        todaySeconds: 60,
        allHasanat: 1000,
        allVerses: 50,
        user: { username: "alice", fullName: "Alice" },
      },
    ] as never);

    const req = makeReq(undefined, { scope: "friends", period: "today" });
    const res = await getLeaderboard(req);
    const body = await res.json();

    expect(res.status).toBe(200);
    // Only the caller (shown as "You")
    expect(body.rows).toHaveLength(1);
    expect(body.rows[0].isYou).toBe(true);
    // Bob (OTHER) is not in the list
    expect(body.rows.map((r: { name: string }) => r.name)).not.toContain("Bob");
  });
});

// ═══════════════════════════════════════════════════════════════════════════
// 5b. …and the same stranger IS on Everyone
// ═══════════════════════════════════════════════════════════════════════════
describe("GET /api/quran/leaderboard?scope=global – stranger present", () => {
  it("lists a user with a username who is not a friend, by username", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(CALLER as never);
    callerHasUsername("alice");
    vi.mocked(prisma.quranScore.findUnique).mockResolvedValue(null);
    vi.mocked(prisma.quranScore.findMany).mockResolvedValue([
      { userId: OTHER.id, allHasanat: 5000, allVerses: 90, user: { username: "bob_99", fullName: "Bob" } },
    ] as never);
    // Not a friend: the global route never consults friendships at all.
    const res = await getLeaderboard(makeReq(undefined, { scope: "global", period: "all" }));
    const body = await res.json();

    expect(body.rows).toHaveLength(1);
    expect(body.rows[0]).toMatchObject({ name: "bob_99", rank: 1, isYou: false });
    expect(prisma.friendship.findMany).not.toHaveBeenCalled();
  });

  it("shows the public display name with the username, never the account name", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(CALLER as never);
    callerHasUsername("alice");
    vi.mocked(prisma.quranScore.findUnique).mockResolvedValue(null);
    vi.mocked(prisma.quranScore.findMany).mockResolvedValue([
      { userId: OTHER.id, allHasanat: 5000, allVerses: 90, user: { username: "bob_99", displayName: "Bob K.", fullName: "Robert Private Surname" } },
      { userId: "user-c", allHasanat: 4000, allVerses: 80, user: { username: "carol", displayName: null, fullName: "Carol Realname" } },
    ] as never);

    const res = await getLeaderboard(makeReq(undefined, { scope: "global", period: "all" }));
    const body = await res.json();

    expect(body.rows[0]).toMatchObject({ name: "Bob K.", username: "bob_99" });
    // No display name: falls back to the username, not the real account name.
    expect(body.rows[1]).toMatchObject({ name: "carol", username: "carol" });
    expect(JSON.stringify(body)).not.toContain("Private Surname");
    expect(JSON.stringify(body)).not.toContain("Realname");
  });

  it("includes a caller with a username outside the top 100 as their own row", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(CALLER as never);
    callerHasUsername("alice");
    vi.mocked(prisma.quranScore.findUnique).mockResolvedValue({
      userId: CALLER.id, allHasanat: 10, allVerses: 1,
    } as never);
    vi.mocked(prisma.quranScore.findMany).mockResolvedValue([] as never);

    const res = await getLeaderboard(makeReq(undefined, { scope: "global", period: "all" }));
    const body = await res.json();
    expect(body.rows.find((r: { isYou: boolean }) => r.isYou)).toBeDefined();
  });
});

describe("GET /api/quran/leaderboard – today uses the phone's day", () => {
  it("counts a friend's stale day as zero when the phone sends a newer date", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(CALLER as never);
    callerHasUsername("alice");
    vi.mocked(prisma.friendship.findMany).mockResolvedValue([
      { requesterId: CALLER.id, addresseeId: OTHER.id },
    ] as never);
    vi.mocked(prisma.quranScore.findMany).mockResolvedValue([
      { userId: CALLER.id, todayDate: "2026-12-16", todayHasanat: 100, todayVerses: 5, allHasanat: 1000, allVerses: 50, user: { username: "alice", fullName: "Alice" } },
      { userId: OTHER.id, todayDate: "2026-12-15", todayHasanat: 9000, todayVerses: 90, allHasanat: 20000, allVerses: 900, user: { username: "bob", fullName: "Bob" } },
    ] as never);

    const res = await getLeaderboard(
      makeReq(undefined, { scope: "friends", period: "today", date: "2026-12-16" }),
    );
    const body = await res.json();
    const bob = body.rows.find((r: { name: string }) => r.name === "bob");
    expect(bob.hasanat).toBe(0); // Bob's 9000 was yesterday
    expect(body.rows[0].isYou).toBe(true);
  });

  it("rejects a malformed date", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(CALLER as never);
    callerHasUsername("alice");
    const res = await getLeaderboard(makeReq(undefined, { scope: "global", period: "today", date: "yesterday" }));
    expect(res.status).toBe(400);
  });
});

// ═══════════════════════════════════════════════════════════════════════════
// 6. Score validation
// ═══════════════════════════════════════════════════════════════════════════
describe("POST /api/quran/score – validation and plausibility", () => {
  const base = {
    todayDate: "2026-12-16",
    todayVerses: 10,
    todayHasanat: 500,
    todaySeconds: 60,
    allVerses: 100,
    allHasanat: 5000,
    allSeconds: 600,
  };
  const stored = (allHasanat: number) => ({
    id: "s", userId: CALLER.id, todayDate: "2026-12-16",
    todayVerses: 10, todayHasanat: 500, todaySeconds: 60,
    allVerses: 100, allHasanat, allSeconds: 600, updatedAt: new Date(),
  });

  it("rejects negative numbers", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(CALLER as never);
    const res = await postScore(makeReq({ ...base, allHasanat: -5 }));
    expect(res.status).toBe(400);
    expect(prisma.quranScore.create).not.toHaveBeenCalled();
  });

  it("accepts a long-time reader whose all-time total is well past one Quran", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(CALLER as never);
    vi.mocked(prisma.quranScore.findUnique).mockResolvedValue(stored(10_000_000) as never);
    vi.mocked(prisma.quranScore.update).mockResolvedValue({} as never);

    const res = await postScore(makeReq({ ...base, allHasanat: 10_000_500 }));
    expect(res.status).toBe(200);
  });

  it("rejects one sync that adds more than a full reading of the Quran", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(CALLER as never);
    vi.mocked(prisma.quranScore.findUnique).mockResolvedValue(stored(1000) as never);

    const res = await postScore(makeReq({ ...base, allHasanat: 1000 + 4_000_000 }));
    expect(res.status).toBe(422);
    expect(prisma.quranScore.update).not.toHaveBeenCalled();
  });

  it("never lowers the all-time total", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(CALLER as never);
    vi.mocked(prisma.quranScore.findUnique).mockResolvedValue(stored(8000) as never);
    vi.mocked(prisma.quranScore.update).mockResolvedValue({} as never);

    await postScore(makeReq({ ...base, allHasanat: 5000 }));
    expect(prisma.quranScore.update).toHaveBeenCalledWith(
      expect.objectContaining({ data: expect.objectContaining({ allHasanat: 8000 }) }),
    );
  });

  it("starts a new day from the phone's numbers instead of keeping yesterday's higher total", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(CALLER as never);
    vi.mocked(prisma.quranScore.findUnique).mockResolvedValue({ ...stored(5000), todayDate: "2026-12-15", todayHasanat: 9999 } as never);
    vi.mocked(prisma.quranScore.update).mockResolvedValue({} as never);

    await postScore(makeReq(base));
    expect(prisma.quranScore.update).toHaveBeenCalledWith(
      expect.objectContaining({ data: expect.objectContaining({ todayDate: "2026-12-16", todayHasanat: 500 }) }),
    );
  });
});

// ═══════════════════════════════════════════════════════════════════════════
// 7. Friend request edge cases
// ═══════════════════════════════════════════════════════════════════════════
describe("POST /api/friends – edge cases", () => {
  it("accepts instead of erroring when the other person already asked me", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(CALLER as never);
    vi.mocked(prisma.user.findUnique).mockResolvedValue({ id: OTHER.id, fullName: "Bob" } as never);
    vi.mocked(prisma.friendship.findFirst).mockResolvedValue({
      id: "f1", status: "PENDING", requesterId: OTHER.id,
    } as never);
    vi.mocked(prisma.friendship.update).mockResolvedValue({} as never);

    const res = await postFriends(makeReq({ code: "sr-abcdef" }));
    const body = await res.json();

    expect(res.status).toBe(200);
    expect(body.accepted).toBe(true);
    expect(prisma.friendship.update).toHaveBeenCalledWith(
      expect.objectContaining({ data: { status: "ACCEPTED" } }),
    );
    expect(prisma.user.findUnique).toHaveBeenCalledWith(
      expect.objectContaining({ where: { friendCode: "SR-ABCDEF" } }), // normalised
    );
  });

  it("refuses to add yourself", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(CALLER as never);
    vi.mocked(prisma.user.findUnique).mockResolvedValue({ id: CALLER.id, fullName: "Alice" } as never);
    const res = await postFriends(makeReq({ code: "SR-ABCDEF" }));
    expect(res.status).toBe(422);
    expect(prisma.friendship.create).not.toHaveBeenCalled();
  });

  it("does not duplicate a request that is already pending from me", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(CALLER as never);
    vi.mocked(prisma.user.findUnique).mockResolvedValue({ id: OTHER.id, fullName: "Bob" } as never);
    vi.mocked(prisma.friendship.findFirst).mockResolvedValue({
      id: "f1", status: "PENDING", requesterId: CALLER.id,
    } as never);
    const res = await postFriends(makeReq({ code: "SR-ABCDEF" }));
    expect(res.status).toBe(422);
    expect(prisma.friendship.create).not.toHaveBeenCalled();
  });
});

// ═══════════════════════════════════════════════════════════════════════════
// 7. Usernames: unique, lowercase, validated
// ═══════════════════════════════════════════════════════════════════════════
describe("POST /api/account/username", () => {
  it("saves a valid username lowercased", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue({ ...CALLER, id: "u-name-1" } as never);
    // current user has none, and nobody owns it
    vi.mocked(prisma.user.findUnique)
      .mockResolvedValueOnce({ username: null } as never)
      .mockResolvedValueOnce(null);
    vi.mocked(prisma.user.update).mockResolvedValue({} as never);

    const res = await postUsername(makeReq({ username: "  Ahmad_99 " }));
    const body = await res.json();

    expect(res.status).toBe(200);
    expect(body.username).toBe("ahmad_99");
    expect(prisma.user.update).toHaveBeenCalledWith(
      expect.objectContaining({ data: expect.objectContaining({ username: "ahmad_99" }) }),
    );
  });

  it("returns 409 when someone else already has it (case-insensitive)", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue({ ...CALLER, id: "u-name-2" } as never);
    vi.mocked(prisma.user.findUnique)
      .mockResolvedValueOnce({ username: null } as never)
      .mockResolvedValueOnce({ id: "someone-else" } as never);

    const res = await postUsername(makeReq({ username: "ALICE" }));

    expect(res.status).toBe(409);
    expect(prisma.user.findUnique).toHaveBeenLastCalledWith(
      expect.objectContaining({ where: { username: "alice" } }),
    );
    expect(prisma.user.update).not.toHaveBeenCalled();
  });

  it("returns 409 when a concurrent claim wins the unique index", async () => {
    const { Prisma } = await import("@prisma/client");
    vi.mocked(getCurrentUser).mockResolvedValue({ ...CALLER, id: "u-name-3" } as never);
    vi.mocked(prisma.user.findUnique)
      .mockResolvedValueOnce({ username: null } as never)
      .mockResolvedValueOnce(null);
    vi.mocked(prisma.user.update).mockRejectedValue(
      new Prisma.PrismaClientKnownRequestError("dup", { code: "P2002", clientVersion: "test" }),
    );

    const res = await postUsername(makeReq({ username: "racer" }));
    expect(res.status).toBe(409);
  });

  it.each(["ab", "a".repeat(21), "has space", "emoji😀x", "dash-ed", "نور_user", "Admin", "guest", "you"])(
    "rejects %j",
    async (bad) => {
      vi.mocked(getCurrentUser).mockResolvedValue({ ...CALLER, id: "u-name-4" } as never);
      const res = await postUsername(makeReq({ username: bad }));
      expect(res.status).toBe(422);
      expect(prisma.user.update).not.toHaveBeenCalled();
    },
  );

  it("requires a username and a session", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue({ ...CALLER, id: "u-name-5" } as never);
    expect((await postUsername(makeReq({}))).status).toBe(400);

    vi.mocked(getCurrentUser).mockResolvedValue(null);
    expect((await postUsername(makeReq({ username: "valid_name" }))).status).toBe(401);
  });

  it("is rate limited per account", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue({ ...CALLER, id: "u-name-6" } as never);
    vi.mocked(prisma.user.findUnique).mockResolvedValue({ username: "same_name" } as never);
    let last = 200;
    for (let i = 0; i < 11; i++) {
      last = (await postUsername(makeReq({ username: "same_name" }))).status;
    }
    expect(last).toBe(429);
  });

  it("GET returns the caller's username or null", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue(CALLER as never);
    vi.mocked(prisma.user.findUnique).mockResolvedValue({ username: "alice" } as never);
    expect((await (await getUsername()).json()).username).toBe("alice");
    vi.mocked(prisma.user.findUnique).mockResolvedValue({ username: null } as never);
    expect((await (await getUsername()).json()).username).toBeNull();
  });

  it("saves a trimmed display name next to the username", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue({ ...CALLER, id: "u-name-7" } as never);
    vi.mocked(prisma.user.findUnique)
      .mockResolvedValueOnce({ username: null, displayName: null } as never)
      .mockResolvedValueOnce(null);
    vi.mocked(prisma.user.update).mockResolvedValue({} as never);

    const res = await postUsername(makeReq({ username: "ahmad_99", displayName: "  Ahmad \n  K.  " }));
    const body = await res.json();

    expect(res.status).toBe(200);
    expect(body).toMatchObject({ username: "ahmad_99", displayName: "Ahmad K." });
    expect(prisma.user.update).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({ username: "ahmad_99", displayName: "Ahmad K." }),
      }),
    );
  });

  it("leaves the display name alone when it is not sent", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue({ ...CALLER, id: "u-name-8" } as never);
    vi.mocked(prisma.user.findUnique)
      .mockResolvedValueOnce({ username: null, displayName: "Keep Me" } as never)
      .mockResolvedValueOnce(null);
    vi.mocked(prisma.user.update).mockResolvedValue({} as never);

    const res = await postUsername(makeReq({ username: "newname" }));
    const body = await res.json();

    expect(body.displayName).toBe("Keep Me");
    const data = vi.mocked(prisma.user.update).mock.calls[0][0].data as Record<string, unknown>;
    expect("displayName" in data).toBe(false);
  });

  it("clears the display name when sent empty", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue({ ...CALLER, id: "u-name-9" } as never);
    vi.mocked(prisma.user.findUnique).mockResolvedValueOnce({ username: "same_one", displayName: "Old" } as never);
    vi.mocked(prisma.user.update).mockResolvedValue({} as never);

    const res = await postUsername(makeReq({ username: "same_one", displayName: "   " }));

    expect(res.status).toBe(200);
    // same username: no uniqueness lookup, just the display-name update
    expect(prisma.user.findUnique).toHaveBeenCalledTimes(1);
    expect(prisma.user.update).toHaveBeenCalledWith(
      expect.objectContaining({ data: expect.objectContaining({ displayName: null }) }),
    );
  });

  it("rejects a display name over 40 characters and a non-string one", async () => {
    vi.mocked(getCurrentUser).mockResolvedValue({ ...CALLER, id: "u-name-10" } as never);
    expect((await postUsername(makeReq({ username: "valid_name", displayName: "x".repeat(41) }))).status).toBe(422);
    expect((await postUsername(makeReq({ username: "valid_name", displayName: 42 }))).status).toBe(400);
    expect(prisma.user.update).not.toHaveBeenCalled();
  });
});
