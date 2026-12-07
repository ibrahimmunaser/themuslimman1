import { NextRequest, NextResponse } from "next/server";
import { stripe } from "@/lib/stripe";
import { getCurrentUser } from "@/lib/auth";
import { hasActiveCourseAccess, getUserAccessInfo, getActiveSubscription } from "@/lib/access";
import { checkRateLimit, getIP } from "@/lib/rate-limit";
import { lifetimePriceMetadata, quoteFromHeaderBag } from "@/lib/request-country-price";

// ── Price ID environment variables ────────────────────────────────────────────
// New unified naming convention. Old STRIPE_MONTHLY_PRICE_ID / STRIPE_FAMILY_MONTHLY_PRICE_ID
// remain as fallbacks so existing deployments continue to work before env vars are updated.

const INDIVIDUAL_MONTHLY_PRICE_ID    =
  process.env.STRIPE_PRICE_INDIVIDUAL_MONTHLY ?? process.env.STRIPE_MONTHLY_PRICE_ID ?? "";
const FAMILY_MONTHLY_PRICE_ID        =
  process.env.STRIPE_PRICE_FAMILY_MONTHLY ?? process.env.STRIPE_FAMILY_MONTHLY_PRICE_ID ?? "";
const FAMILY_LIFETIME_PRICE_ID       =
  process.env.STRIPE_PRICE_FAMILY_LIFETIME ?? process.env.STRIPE_FAMILY_LIFETIME_PRICE_ID ?? "";

/**
 * POST /api/stripe/create-checkout-session
 *
 * Legacy Stripe Checkout Session path. Gates mirror create-*-intent. Trial
 * types are rejected (410); family types are rejected (410); individual
 * monthly and individual lifetime are the supported plans.
 */
export async function POST(request: NextRequest) {
  try {
    const ip = getIP(request);
    const rl = await checkRateLimit(`checkout-session:${ip}`, 20, 15 * 60 * 1000);
    if (!rl.allowed) {
      return NextResponse.json(
        { error: "Too many attempts. Please try again later." },
        { status: 429, headers: { "Retry-After": String(rl.retryAfterSeconds) } }
      );
    }

    const user = await getCurrentUser();
    if (!user) {
      return NextResponse.json(
        { error: "You must be logged in to checkout" },
        { status: 401 }
      );
    }

    const body = await request.json() as { type?: string };

    // A request must name its plan. This used to default to the $1 trial, so an
    // empty body silently started one.
    if (typeof body.type !== "string" || body.type.trim() === "") {
      return NextResponse.json(
        { error: "A checkout type is required." },
        { status: 400 },
      );
    }
    const checkoutType = body.type.trim();

    // The free / $1 trial is discontinued (see create-trial-intent and the
    // /checkout redirect). Reject new trial checkouts server-side so a direct
    // request cannot start one. Existing trial subscriptions are unaffected:
    // they live in Stripe and are managed by the webhook, not this route.
    if (checkoutType.endsWith("-trial")) {
      return NextResponse.json(
        { error: "The free trial is no longer available." },
        { status: 410 },
      );
    }

    if (checkoutType.startsWith("family")) {
      return NextResponse.json(
        { error: "Family plans are no longer available." },
        { status: 410 },
      );
    }

    const [access, activeSub] = await Promise.all([
      getUserAccessInfo(user.id, user.hasPaid),
      getActiveSubscription(user.id),
    ]);

    // Mobile IAP subscribers already have access — don't open a second Stripe sub.
    if (access.mobilePurchase && checkoutType !== "family-lifetime") {
      const appUrl = process.env.NEXT_PUBLIC_APP_URL ?? "https://themuslimman.com";
      return NextResponse.json({ url: `${appUrl}/seerah` });
    }

    if (activeSub && !checkoutType.includes("lifetime")) {
      return NextResponse.json(
        {
          error: "You already have an open subscription. Update payment on the billing page.",
          hasActiveSubscription: true,
        },
        { status: 409 },
      );
    }

    // Short-circuit: user already has active access.
    // Exception: individual lifetime holders may still proceed to family-lifetime.
    const alreadyHasAccess = await hasActiveCourseAccess(user.id, user.hasPaid);
    if (alreadyHasAccess || access.hasLifetime) {
      const isIndividualLifetimeUpgrade =
        checkoutType === "family-lifetime" &&
        access.hasLifetime &&
        user.planType !== "family";
      if (!isIndividualLifetimeUpgrade) {
        const appUrl = process.env.NEXT_PUBLIC_APP_URL ?? "https://themuslimman.com";
        return NextResponse.json({ url: `${appUrl}/seerah` });
      }
    }

    const appUrl = process.env.NEXT_PUBLIC_APP_URL ?? "https://themuslimman.com";

    // Ensure or create Stripe customer so the subscription links to the user account
    const { prisma } = await import("@/lib/db");
    const dbUser = await prisma.user.findUnique({
      where: { id: user.id },
      select: { stripeCustomerId: true },
    });
    let customerId = dbUser?.stripeCustomerId ?? undefined;
    if (!customerId) {
      const customer = await stripe.customers.create({
        email: user.email,
        name: user.fullName ?? undefined,
        metadata: { userId: user.id },
      });
      customerId = customer.id;
      await prisma.user.update({
        where: { id: user.id },
        data: { stripeCustomerId: customerId },
      });
    }

    let session: Awaited<ReturnType<typeof stripe.checkout.sessions.create>>;

    switch (checkoutType) {
      // ── Individual lifetime: country tier, one-time ─────────────────────────
      case "individual-lifetime": {
        const lifetimeQuote = quoteFromHeaderBag((name) => request.headers.get(name));
        session = await stripe.checkout.sessions.create({
          mode: "payment",
          customer: customerId,
          line_items: [{
            quantity: 1,
            price_data: {
              currency: "usd",
              unit_amount: lifetimeQuote.amountCents,
              product_data: {
                name: "Complete Seerah Lifetime",
                description: "One-time unlock of the full course. All languages included.",
              },
            },
          }],
          payment_intent_data: {
            metadata: {
              userId: user.id,
              planId: "complete",
              planName: "Complete Seerah",
              packageType: "individual",
              ...lifetimePriceMetadata(lifetimeQuote),
            },
          },
          metadata: {
            userId: user.id,
            planId: "complete",
            packageType: "individual",
            ...lifetimePriceMetadata(lifetimeQuote),
          },
          success_url: `${appUrl}/payment/success?type=lifetime&session_id={CHECKOUT_SESSION_ID}`,
          cancel_url: `${appUrl}/checkout?plan=individual-lifetime`,
          allow_promotion_codes: true,
        });
        break;
      }

      // ── Family lifetime: $79 one-time ───────────────────────────────────────
      case "family-lifetime": {
        if (!FAMILY_LIFETIME_PRICE_ID.startsWith("price_")) {
          console.error(
            "[CHECKOUT-SESSION] Family lifetime price ID not configured.",
            "STRIPE_PRICE_FAMILY_LIFETIME:", FAMILY_LIFETIME_PRICE_ID
          );
          return NextResponse.json(
            { error: "Family lifetime checkout is not configured. Contact support." },
            { status: 500 }
          );
        }
        session = await stripe.checkout.sessions.create({
          mode: "payment",
          customer: customerId,
          line_items: [{ price: FAMILY_LIFETIME_PRICE_ID, quantity: 1 }],
          payment_intent_data: {
            metadata: {
              userId: user.id,
              planId: "family",
              planName: "Complete Seerah Family",
              packageType: "family",
            },
          },
          metadata: { userId: user.id, planId: "family", packageType: "family" },
          success_url: `${appUrl}/payment/success?type=family-lifetime&session_id={CHECKOUT_SESSION_ID}`,
          cancel_url: `${appUrl}/checkout?plan=family-lifetime`,
          allow_promotion_codes: true,
        });
        break;
      }

      // ── Individual monthly (also accepts "individual-monthly" alias) ──────────
      case "individual-monthly":
      case "monthly": {
        if (!INDIVIDUAL_MONTHLY_PRICE_ID.startsWith("price_")) {
          return NextResponse.json(
            { error: "Monthly subscription is not configured. Contact support." },
            { status: 500 }
          );
        }
        session = await stripe.checkout.sessions.create({
          mode: "subscription",
          customer: customerId,
          line_items: [{ price: INDIVIDUAL_MONTHLY_PRICE_ID, quantity: 1 }],
          subscription_data: {
            metadata: { userId: user.id, planType: "individual" },
          },
          metadata: { userId: user.id, planType: "individual" },
          success_url: `${appUrl}/payment/success?type=subscription&session_id={CHECKOUT_SESSION_ID}`,
          cancel_url: `${appUrl}/pricing`,
          allow_promotion_codes: true,
        });
        break;
      }

      // ── Legacy family monthly (no trial) ────────────────────────────────────
      case "family-monthly": {
        if (!FAMILY_MONTHLY_PRICE_ID.startsWith("price_")) {
          return NextResponse.json(
            { error: "Family monthly subscription is not configured. Contact support." },
            { status: 500 }
          );
        }
        session = await stripe.checkout.sessions.create({
          mode: "subscription",
          customer: customerId,
          line_items: [{ price: FAMILY_MONTHLY_PRICE_ID, quantity: 1 }],
          subscription_data: {
            metadata: { userId: user.id, planType: "family", planId: "familyMonthly" },
          },
          metadata: { userId: user.id, planType: "family" },
          success_url: `${appUrl}/payment/success?type=family-subscription&session_id={CHECKOUT_SESSION_ID}`,
          cancel_url: `${appUrl}/pricing`,
          allow_promotion_codes: true,
        });
        break;
      }

      default:
        return NextResponse.json(
          { error: `Unknown checkout type: ${checkoutType}` },
          { status: 400 }
        );
    }

    console.log(
      `[CHECKOUT-SESSION] Created session ${session.id} type=${checkoutType} for user ${user.id}`
    );
    return NextResponse.json({ url: session.url });
  } catch (error) {
    console.error("[CHECKOUT-SESSION] Error creating session:", error);
    const message = error instanceof Error ? error.message : "Unknown error";
    return NextResponse.json(
      { error: `Failed to create checkout session: ${message}` },
      { status: 500 }
    );
  }
}
