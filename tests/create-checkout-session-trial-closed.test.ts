/**
 * AUTOMATED TESTS: POST /api/stripe/create-checkout-session — discontinued trial
 *
 * The free / $1 trial is no longer sold. This route used to default to the
 * trial when the request body had no `type`, and still contained trial
 * branches. A direct request must not be able to start a new trial, while
 * individual monthly and individual lifetime checkout must keep working.
 */

import { describe, it, expect, vi, beforeEach } from "vitest";

vi.mock("@/lib/auth", () => ({ getCurrentUser: vi.fn() }));
vi.mock("@/lib/rate-limit", () => ({
  checkRateLimit: vi.fn(async () => ({ allowed: true, retryAfterSeconds: 0 })),
  getIP: vi.fn(() => "127.0.0.1"),
}));
vi.mock("@/lib/access", () => ({
  hasActiveCourseAccess: vi.fn(async () => false),
  getUserAccessInfo: vi.fn(async () => ({ mobilePurchase: false, hasLifetime: false })),
  getActiveSubscription: vi.fn(async () => null),
}));
vi.mock("@/lib/db", () => ({
  prisma: {
    user: {
      findUnique: vi.fn(async () => ({ stripeCustomerId: "cus_existing" })),
      update: vi.fn(),
    },
    subscription: { findFirst: vi.fn(async () => null) },
  },
}));
vi.mock("@/lib/stripe", () => ({
  stripe: {
    customers: { create: vi.fn() },
    checkout: {
      sessions: { create: vi.fn(async () => ({ id: "cs_test_1", url: "https://stripe.test/pay" })) },
    },
  },
}));

// Price IDs are read at module load, so set them before importing the route.
vi.hoisted(() => {
  process.env.STRIPE_PRICE_INDIVIDUAL_MONTHLY = "price_monthly_test";
  process.env.STRIPE_PRICE_INDIVIDUAL_TRIAL_FEE = "price_trial_fee_test";
  process.env.STRIPE_PRICE_FAMILY_TRIAL_FEE = "price_family_trial_fee_test";
});

import { getCurrentUser } from "@/lib/auth";
import { stripe } from "@/lib/stripe";
import { POST } from "@/app/api/stripe/create-checkout-session/route";

// eslint-disable-next-line @typescript-eslint/no-explicit-any
function fakeRequest(body: any) {
  return {
    json: async () => body,
    headers: new Headers(),
  } as unknown as Parameters<typeof POST>[0];
}

const createSession = stripe.checkout.sessions.create as ReturnType<typeof vi.fn>;

beforeEach(() => {
  vi.clearAllMocks();
  (getCurrentUser as ReturnType<typeof vi.fn>).mockResolvedValue({
    id: "user_1",
    email: "u@example.com",
    fullName: "Test User",
    hasPaid: false,
    planType: "individual",
  });
});

describe("create-checkout-session — trial is closed", () => {
  it.each(["individual-trial", "family-trial"])("rejects %s with 410 and never calls Stripe", async (type) => {
    const res = await POST(fakeRequest({ type }));
    expect(res.status).toBe(410);
    expect(createSession).not.toHaveBeenCalled();
    expect(stripe.customers.create).not.toHaveBeenCalled();
  });

  it("rejects a request with no type (it used to default to the trial)", async () => {
    for (const body of [{}, { type: "" }, { type: "   " }, { type: null }]) {
      const res = await POST(fakeRequest(body));
      expect(res.status).toBe(400);
    }
    expect(createSession).not.toHaveBeenCalled();
  });

  it("still rejects trial requests for a signed-in user who has never had a subscription", async () => {
    const res = await POST(fakeRequest({ type: "individual-trial" }));
    expect(res.status).toBe(410);
    expect(createSession).not.toHaveBeenCalled();
  });

  it("does not let an unauthenticated caller start anything", async () => {
    (getCurrentUser as ReturnType<typeof vi.fn>).mockResolvedValue(null);
    const res = await POST(fakeRequest({ type: "individual-trial" }));
    expect(res.status).toBe(401);
    expect(createSession).not.toHaveBeenCalled();
  });
});

describe("create-checkout-session — other checkout types are unaffected", () => {
  it.each(["individual-monthly", "monthly"])("%s creates a plain subscription session with no trial", async (type) => {
    const res = await POST(fakeRequest({ type }));
    expect(res.status).toBe(200);
    expect(createSession).toHaveBeenCalledTimes(1);
    const arg = createSession.mock.calls[0][0];
    expect(arg.mode).toBe("subscription");
    expect(arg.line_items).toEqual([{ price: "price_monthly_test", quantity: 1 }]);
    expect(arg.subscription_data.trial_period_days).toBeUndefined();
    expect(JSON.stringify(arg)).not.toContain("isTrial");
    expect(JSON.stringify(arg)).not.toContain("price_trial_fee_test");
  });

  it("individual-lifetime creates a one-time payment session", async () => {
    const res = await POST(fakeRequest({ type: "individual-lifetime" }));
    expect(res.status).toBe(200);
    expect(createSession).toHaveBeenCalledTimes(1);
    const arg = createSession.mock.calls[0][0];
    expect(arg.mode).toBe("payment");
    expect(arg.line_items[0].price_data.currency).toBe("usd");
    expect(arg.metadata.packageType).toBe("individual");
  });

  it("family types are still rejected (410) and unknown types still 400", async () => {
    expect((await POST(fakeRequest({ type: "family-lifetime" }))).status).toBe(410);
    expect((await POST(fakeRequest({ type: "gift" }))).status).toBe(400);
    expect(createSession).not.toHaveBeenCalled();
  });
});
