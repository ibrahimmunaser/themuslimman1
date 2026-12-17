import { NextRequest, NextResponse } from "next/server";
import { prisma } from "@/lib/db";
import { getCurrentUser } from "@/lib/auth";

/**
 * POST /api/friends/respond
 *
 * Body: { friendshipId: string, action: "accept" | "decline" }
 *
 * Only the addressee (the person whose code was entered) may respond.
 */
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

  const { friendshipId, action } = body as Record<string, unknown>;

  if (typeof friendshipId !== "string" || !friendshipId.trim()) {
    return NextResponse.json({ error: "friendshipId is required" }, { status: 400 });
  }
  if (action !== "accept" && action !== "decline") {
    return NextResponse.json({ error: "action must be 'accept' or 'decline'" }, { status: 400 });
  }

  const friendship = await prisma.friendship.findUnique({
    where: { id: friendshipId },
    select: { id: true, addresseeId: true, status: true },
  });

  if (!friendship) {
    return NextResponse.json({ error: "Friend request not found" }, { status: 404 });
  }
  if (friendship.addresseeId !== user.id) {
    return NextResponse.json({ error: "Not authorised" }, { status: 403 });
  }
  if (friendship.status !== "PENDING") {
    return NextResponse.json(
      { error: "This request has already been resolved" },
      { status: 422 },
    );
  }

  const newStatus = action === "accept" ? "ACCEPTED" : "DECLINED";
  await prisma.friendship.update({
    where: { id: friendshipId },
    data: { status: newStatus },
  });

  return NextResponse.json({ success: true, status: newStatus });
}
