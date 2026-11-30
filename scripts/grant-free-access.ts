// Usage: npx tsx scripts/grant-free-access.ts <email> ["Full Name"]
// Grants a free lifetime ("complete") account and emails a set-password link.
import "dotenv/config";
import { PrismaClient } from "@prisma/client";
import { nanoid } from "nanoid";
import { createHash } from "crypto";
import { Resend } from "resend";

const prisma = new PrismaClient();
const hashToken = (raw: string) => createHash("sha256").update(raw).digest("hex");

async function main() {
  const email = process.argv[2]?.toLowerCase().trim();
  if (!email) throw new Error("Email required");
  const fullName = process.argv[3]?.trim() || email.split("@")[0];
  const appUrl = process.env.GRANT_APP_URL || "https://themuslimman.com";

  let user = await prisma.user.findUnique({ where: { email } });
  if (!user) {
    user = await prisma.user.create({
      data: {
        id: crypto.randomUUID(),
        updatedAt: new Date(),
        fullName,
        email,
        passwordHash: null,
        role: "student",
        emailVerified: true,
        studentProfile: {
          create: { id: crypto.randomUUID(), isActive: true, updatedAt: new Date() },
        },
      },
    });
    console.log("Created user", user.id);
  } else {
    console.log("User exists", user.id, "hasPassword:", !!user.passwordHash);
  }

  const piId = `free_grant_${user.id}`;
  await prisma.purchase.upsert({
    where: { stripePaymentIntentId: piId },
    create: {
      id: crypto.randomUUID(),
      updatedAt: new Date(),
      userId: user.id,
      planId: "complete",
      planName: "Complete Seerah (complimentary)",
      amount: 0,
      currency: "usd",
      stripePaymentIntentId: piId,
      status: "succeeded",
    },
    update: { status: "succeeded", updatedAt: new Date() },
  });
  await prisma.user.update({ where: { id: user.id }, data: { hasPaid: true, isActive: true } });
  console.log("Access granted");

  // Setup token (48h) — works with /set-password if no password yet,
  // otherwise use a regular reset token for /reset-password.
  const rawToken = nanoid(32);
  const hasPassword = !!user.passwordHash;
  const prefix = hasPassword ? "reset" : "setup";
  await prisma.user.update({
    where: { id: user.id },
    data: {
      passwordResetToken: hashToken(`${prefix}:${rawToken}`),
      passwordResetExpiry: new Date(Date.now() + 48 * 60 * 60 * 1000),
    },
  });
  const url = `${appUrl}/${hasPassword ? "reset-password" : "set-password"}?token=${rawToken}`;

  const resend = new Resend(process.env.RESEND_API_KEY);
  const res = await resend.emails.send({
    from: process.env.EMAIL_FROM ?? "TheMuslimMan <noreply@themuslimman.com>",
    to: email,
    subject: "Your free Complete Seerah account is ready",
    html: `<!DOCTYPE html><html><body style="font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,sans-serif;line-height:1.6;color:#333;max-width:600px;margin:0 auto;padding:20px;">
<div style="background:linear-gradient(135deg,#1a1a1a 0%,#2d2d2d 100%);padding:30px 20px;text-align:center;border-radius:12px 12px 0 0;"><h1 style="color:#f4c542;margin:0;font-size:24px;">Your Free Account Is Ready</h1></div>
<div style="background:#fff;padding:40px 30px;border:1px solid #e5e5e5;border-top:none;border-radius:0 0 12px 12px;">
<p style="font-size:16px;">Assalamu Alaykum,</p>
<p style="font-size:15px;">We've given you full, complimentary access to <strong>Complete Seerah</strong>. Click the button below to choose your password and start learning.</p>
<div style="text-align:center;margin:32px 0;"><a href="${url}" style="display:inline-block;background:#f4c542;color:#1a1a1a;text-decoration:none;padding:16px 40px;border-radius:8px;font-weight:700;font-size:16px;">Set My Password</a></div>
<p style="font-size:13px;color:#888;text-align:center;">This link expires in 48 hours. If it stops working, use <a href="${appUrl}/forgot-password" style="color:#b8960c;">Forgot Password</a> to get a new one.</p>
</div></body></html>`,
  });
  console.log("Email result:", JSON.stringify(res));
}

main().catch((e) => { console.error(e); process.exit(1); }).finally(() => prisma.$disconnect());
