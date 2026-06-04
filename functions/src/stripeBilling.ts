import {defineSecret, defineString} from "firebase-functions/params";
import {HttpsError} from "firebase-functions/v2/https";
import * as logger from "firebase-functions/logger";
import {FieldValue, Timestamp, type Firestore} from "firebase-admin/firestore";
import Stripe from "stripe";

export const STRIPE_SECRET_KEY = defineSecret("STRIPE_SECRET_KEY");
export const STRIPE_WEBHOOK_SECRET = defineSecret("STRIPE_WEBHOOK_SECRET");
export const STRIPE_EMPLOYER_MONTHLY_PRICE_ID = defineString(
  "STRIPE_EMPLOYER_MONTHLY_PRICE_ID",
  {default: ""},
);
export const APP_PUBLIC_BASE_URL = defineString(
  "APP_PUBLIC_BASE_URL",
  {default: "https://worknow-3af75.web.app"},
);

const BILLING_COLLECTION = "employer_billing";

export type EmployerBillingStatus =
  | "none"
  | "active"
  | "trialing"
  | "past_due"
  | "canceled"
  | "incomplete"
  | "unpaid"
  | "incomplete_expired";

function trimmed(value: string | undefined): string {
  return (value ?? "").trim();
}

function stripeClient(secret: string): Stripe {
  return new Stripe(secret, {apiVersion: "2025-02-24.acacia"});
}

function mapSubscriptionStatus(raw: string | undefined): EmployerBillingStatus {
  switch (trimmed(raw)) {
  case "active":
    return "active";
  case "trialing":
    return "trialing";
  case "past_due":
    return "past_due";
  case "canceled":
    return "canceled";
  case "incomplete":
    return "incomplete";
  case "unpaid":
    return "unpaid";
  case "incomplete_expired":
    return "incomplete_expired";
  default:
    return "none";
  }
}

function isActiveStatus(status: EmployerBillingStatus): boolean {
  return status === "active" || status === "trialing";
}

export async function assertEmployerUser(
  db: Firestore,
  uid: string,
): Promise<void> {
  const snap = await db.collection("users").doc(uid).get();
  const role = trimmed(snap.data()?.role as string | undefined);
  if (role !== "employer") {
    throw new HttpsError("permission-denied", "EMPLOYER_ROLE_REQUIRED");
  }
}

async function readEmployerProfileEmail(
  db: Firestore,
  uid: string,
): Promise<string | null> {
  const snap = await db.collection("employer_profiles").doc(uid).get();
  const email = trimmed(snap.data()?.contactEmail as string | undefined);
  return email || null;
}

export async function getOrCreateStripeCustomer(
  db: Firestore,
  stripe: Stripe,
  uid: string,
  email: string | null,
): Promise<string> {
  const ref = db.collection(BILLING_COLLECTION).doc(uid);
  const existing = await ref.get();
  const existingCustomerId = trimmed(
    existing.data()?.stripeCustomerId as string | undefined,
  );
  if (existingCustomerId) {
    return existingCustomerId;
  }

  const customer = await stripe.customers.create({
    email: email ?? undefined,
    metadata: {employerUid: uid},
  });

  await ref.set(
    {
      uid,
      stripeCustomerId: customer.id,
      stripeSubscriptionId: null,
      status: "none",
      priceId: null,
      currentPeriodEnd: null,
      cancelAtPeriodEnd: false,
      updatedAt: FieldValue.serverTimestamp(),
    },
    {merge: true},
  );

  return customer.id;
}

async function upsertSubscriptionState(
  db: Firestore,
  uid: string,
  subscription: Stripe.Subscription,
): Promise<void> {
  const status = mapSubscriptionStatus(subscription.status);
  const periodEnd = subscription.current_period_end;
  const priceId =
    subscription.items.data[0]?.price?.id?.trim() ?? null;

  await db.collection(BILLING_COLLECTION).doc(uid).set(
    {
      uid,
      stripeCustomerId: trimmed(
        typeof subscription.customer === "string" ?
          subscription.customer :
          subscription.customer?.id,
      ),
      stripeSubscriptionId: subscription.id,
      status,
      priceId,
      currentPeriodEnd: periodEnd > 0 ?
        Timestamp.fromMillis(periodEnd * 1000) :
        null,
      cancelAtPeriodEnd: subscription.cancel_at_period_end === true,
      updatedAt: FieldValue.serverTimestamp(),
    },
    {merge: true},
  );
}

export async function createEmployerSubscriptionCheckout(
  db: Firestore,
  stripeSecret: string,
  priceId: string,
  appBaseUrl: string,
  uid: string,
  authEmail: string | null,
): Promise<{checkoutUrl: string}> {
  const trimmedPrice = trimmed(priceId);
  if (!trimmedPrice) {
    throw new HttpsError("failed-precondition", "STRIPE_NOT_CONFIGURED");
  }

  await assertEmployerUser(db, uid);
  const stripe = stripeClient(stripeSecret);
  const profileEmail = await readEmployerProfileEmail(db, uid);
  const customerId = await getOrCreateStripeCustomer(
    db,
    stripe,
    uid,
    profileEmail ?? authEmail,
  );

  const base = trimmed(appBaseUrl).replace(/\/+$/, "");
  const session = await stripe.checkout.sessions.create({
    mode: "subscription",
    customer: customerId,
    line_items: [{price: trimmedPrice, quantity: 1}],
    success_url: `${base}/employer/billing?checkout=success`,
    cancel_url: `${base}/employer/billing?checkout=cancel`,
    client_reference_id: uid,
    metadata: {employerUid: uid},
    subscription_data: {
      metadata: {employerUid: uid},
    },
    allow_promotion_codes: true,
  });

  if (!session.url) {
    throw new HttpsError("internal", "CHECKOUT_URL_MISSING");
  }

  return {checkoutUrl: session.url};
}

export async function createEmployerBillingPortal(
  db: Firestore,
  stripeSecret: string,
  appBaseUrl: string,
  uid: string,
): Promise<{portalUrl: string}> {
  await assertEmployerUser(db, uid);
  const stripe = stripeClient(stripeSecret);
  const ref = db.collection(BILLING_COLLECTION).doc(uid);
  const snap = await ref.get();
  const customerId = trimmed(snap.data()?.stripeCustomerId as string | undefined);
  if (!customerId) {
    throw new HttpsError("failed-precondition", "BILLING_CUSTOMER_MISSING");
  }

  const base = trimmed(appBaseUrl).replace(/\/+$/, "");
  const session = await stripe.billingPortal.sessions.create({
    customer: customerId,
    return_url: `${base}${"/employer/home?tab=company"}`,
  });

  return {portalUrl: session.url};
}

export async function handleStripeWebhook(
  db: Firestore,
  stripeSecret: string,
  webhookSecret: string,
  rawBody: Buffer,
  signature: string | undefined,
): Promise<void> {
  const stripe = stripeClient(stripeSecret);
  const sig = trimmed(signature);
  if (!sig) {
    throw new HttpsError("invalid-argument", "MISSING_STRIPE_SIGNATURE");
  }

  let event: Stripe.Event;
  try {
    event = stripe.webhooks.constructEvent(rawBody, sig, webhookSecret);
  } catch (error) {
    const message = error instanceof Error ? error.message : String(error);
    logger.warn("stripe_webhook_signature_failed", {message});
    throw new HttpsError("invalid-argument", "INVALID_STRIPE_SIGNATURE");
  }

  switch (event.type) {
  case "checkout.session.completed": {
    const session = event.data.object as Stripe.Checkout.Session;
    if (session.mode !== "subscription") break;
    const employerUid = trimmed(
      session.metadata?.employerUid ??
      session.client_reference_id ??
      undefined,
    );
    const subscriptionId = trimmed(
      typeof session.subscription === "string" ?
        session.subscription :
        session.subscription?.id,
    );
    if (!employerUid || !subscriptionId) break;
    const subscription = await stripe.subscriptions.retrieve(subscriptionId);
    await upsertSubscriptionState(db, employerUid, subscription);
    break;
  }
  case "customer.subscription.created":
  case "customer.subscription.updated":
  case "customer.subscription.deleted": {
    const subscription = event.data.object as Stripe.Subscription;
    const employerUid = trimmed(subscription.metadata?.employerUid);
    if (!employerUid) break;
    if (event.type === "customer.subscription.deleted") {
      await db.collection(BILLING_COLLECTION).doc(employerUid).set(
        {
          stripeSubscriptionId: null,
          status: "canceled",
          cancelAtPeriodEnd: false,
          updatedAt: FieldValue.serverTimestamp(),
        },
        {merge: true},
      );
      break;
    }
    await upsertSubscriptionState(db, employerUid, subscription);
    break;
  }
  case "invoice.payment_failed": {
    const invoice = event.data.object as Stripe.Invoice;
    const subscriptionId = trimmed(
      typeof invoice.subscription === "string" ?
        invoice.subscription :
        invoice.subscription?.id,
    );
    if (!subscriptionId) break;
    const subscription = await stripe.subscriptions.retrieve(subscriptionId);
    const employerUid = trimmed(subscription.metadata?.employerUid);
    if (!employerUid) break;
    await upsertSubscriptionState(db, employerUid, subscription);
    break;
  }
  default:
    break;
  }
}

export {isActiveStatus, mapSubscriptionStatus};
