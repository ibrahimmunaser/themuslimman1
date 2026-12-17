import { NextRequest, NextResponse } from "next/server";
import { randomInt } from "node:crypto";
import { nanoid } from "nanoid";
import { prisma } from "@/lib/db";
import { getCurrentUser } from "@/lib/auth";
import { checkRateLimit, getIP } from "@/lib/rate-limit";

function generateFriendCode(): string {
  // Format: "SR-XXXXXX" using uppercase alphanumeric (no ambiguous chars)
  const chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
  let code = "SR-";
  for (let i = 0; i < 6; i++) {
    code += chars[randomInt(chars.length)];
  }
  return code;
}

/**
 * GET /api/friends
 *
 * Returns:
 * {
 *   myCode: string            // your friend code (created on demand)
 *   myUsername: string | null // your leaderboard username, if chosen
 *   myDisplayName: string | null // your public display name, if set
 *   isGuest: boolean          // true until the account has an email + password
 *   friends: { userId, name, username }[]
 *   incoming: { friendshipId, userId, name, username }[]  // pending requests TO you
 * }
 */
export async function GET(_request: NextRequest) {
  const user = await getCurrentUser();
  if (!user) {
    return NextResponse.json({ error: "Unauthorized" }, { status: 401 });
  }

  // Ensure the user has a friend code (created on first GET)
  let myCode = (
    await prisma.user.findUnique({ where: { id: user.id }, select: { friendCode: true } })
  )?.friendCode;

  if (!myCode) {
    // Generate a unique code with retry
    let attempts = 0;
    while (!myCode && attempts < 5) {
      const candidate = generateFriendCode();
      const existing = await prisma.user.findUnique({
        where: { friendCode: candidate },
        select: { id: true },
      });
      if (!existing) {
        try {
          await prisma.user.update({
            where: { id: user.id },
            data: { friendCode: candidate },
          });
          myCode = candidate;
        } catch {
          // Unique-constraint race with another user claiming the same
          // candidate between the check and the write: try a new one.
        }
      }
      attempts++;
    }
    if (!myCode) {
      return NextResponse.json(
        { error: "Could not assign a friend code. Please try again." },
        { status: 500 },
      );
    }
  }

  const [acceptedFriendships, incomingRequests] = await Promise.all([
    prisma.friendship.findMany({
      where: {
        status: "ACCEPTED",
        OR: [{ requesterId: user.id }, { addresseeId: user.id }],
      },
      include: {
        requester: { select: { id: true, fullName: true, username: true, displayName: true } },
        addressee: { select: { id: true, fullName: true, username: true, displayName: true } },
      },
    }),
    prisma.friendship.findMany({
      where: { addresseeId: user.id, status: "PENDING" },
      include: { requester: { select: { id: true, fullName: true, username: true, displayName: true } } },
    }),
  ]);

  const friends = acceptedFriendships.map((f) => {
    const other = f.requesterId === user.id ? f.addressee : f.requester;
    return {
      userId: other.id,
      name: other.displayName ?? other.username ?? other.fullName,
      username: other.username,
    };
  });

  const incoming = incomingRequests.map((f) => ({
    friendshipId: f.id,
    userId: f.requester.id,
    name: f.requester.displayName ?? f.requester.username ?? f.requester.fullName,
    username: f.requester.username,
  }));

  const me = await prisma.user.findUnique({
    where: { id: user.id },
    select: { username: true, displayName: true },
  });

  return NextResponse.json({
    myCode,
    myUsername: me?.username ?? null,
    myDisplayName: me?.displayName ?? null,
    isGuest: user.isAnonymous === true,
    friends,
    incoming,
  });
}

/**
 * POST /api/friends
 *
 * Body: { code: string }
 *
 * Creates a pending friend request to the user who owns that code.
 * Needs a real account (403 account_required for a device-only guest), so
 * friends can be recovered after a reinstall.
 */
export async function POST(request: NextRequest) {
  const user = await getCurrentUser();
  if (!user) {
    return NextResponse.json({ error: "Unauthorized" }, { status: 401 });
  }
  if (user.isAnonymous) {
    return NextResponse.json(
      { error: "Create an account to add friends", code: "account_required" },
      { status: 403 },
    );
  }

  // The code space is small enough to enumerate, and a hit reveals a name.
  // Limit guesses per account and per IP.
  const [userRl, ipRl] = await Promise.all([
    checkRateLimit(`friend-code:user:${user.id}`, 20, 60 * 60 * 1000),
    checkRateLimit(`friend-code:ip:${getIP(request)}`, 60, 60 * 60 * 1000),
  ]);
  if (!userRl.allowed || !ipRl.allowed) {
    return NextResponse.json(
      { error: "Too many attempts. Please try again later." },
      { status: 429, headers: { "Retry-After": String(userRl.retryAfterSeconds ?? ipRl.retryAfterSeconds ?? 60) } },
    );
  }

  let body: unknown;
  try {
    body = await request.json();
  } catch {
    return NextResponse.json({ error: "Invalid JSON" }, { status: 400 });
  }

  const { code } = (body ?? {}) as Record<string, unknown>;
  if (typeof code !== "string" || !code.trim()) {
    return NextResponse.json({ error: "code is required" }, { status: 400 });
  }

  const normalised = code.trim().toUpperCase();

  const addressee = await prisma.user.findUnique({
    where: { friendCode: normalised },
    select: { id: true, fullName: true, username: true, displayName: true },
  });

  if (!addressee) {
    return NextResponse.json({ error: "Friend code not found" }, { status: 404 });
  }

  if (addressee.id === user.id) {
    return NextResponse.json({ error: "You cannot add yourself" }, { status: 422 });
  }

  // Check for an existing relationship in either direction
  const existing = await prisma.friendship.findFirst({
    where: {
      OR: [
        { requesterId: user.id, addresseeId: addressee.id },
        { requesterId: addressee.id, addresseeId: user.id },
      ],
    },
    select: { id: true, status: true, requesterId: true },
  });

  if (existing) {
    if (existing.status === "ACCEPTED") {
      return NextResponse.json({ error: "Already friends" }, { status: 422 });
    }
    if (existing.status === "PENDING") {
      // They already asked me and I just entered their code: that is a yes.
      if (existing.requesterId === addressee.id) {
        await prisma.friendship.update({
          where: { id: existing.id },
          data: { status: "ACCEPTED" },
        });
        return NextResponse.json({
          success: true,
          accepted: true,
          addresseeName: addressee.displayName ?? addressee.username ?? addressee.fullName,
        });
      }
      return NextResponse.json(
        { error: "A friend request is already pending" },
        { status: 422 },
      );
    }
    // DECLINED — allow re-request by updating
    await prisma.friendship.update({
      where: { id: existing.id },
      data: { status: "PENDING", requesterId: user.id, addresseeId: addressee.id },
    });
    return NextResponse.json({ success: true, addresseeName: addressee.displayName ?? addressee.username ?? addressee.fullName });
  }

  await prisma.friendship.create({
    data: {
      id: nanoid(),
      requesterId: user.id,
      addresseeId: addressee.id,
      status: "PENDING",
    },
  });

  return NextResponse.json({ success: true, addresseeName: addressee.displayName ?? addressee.username ?? addressee.fullName });
}
